#!/usr/bin/env bash
# =============================================================================
# 04_WES_somatic / 01  --  体细胞突变检测：GATK4 + Mutect2 + Panel of Normals
# =============================================================================
#
# 【目标】  WES（全外显子组）FASTQ → 过滤后的体细胞突变 VCF
#           （子宫内膜癌 WES 2019、类肿瘤 WES 2020）
#
# 【在流程中的位置】
#   FASTQ → 【01 本脚本】 → <样本>_filtered.vcf.gz → 02_annovar.sh → 03_mutation_summary.R
#
# 【输入】
#   $1 samples.tsv   样本 <TAB> R1 <TAB> R2 <TAB> role(tumor|normal) <TAB> matched_normal(或 NA) <TAB> pon_group
#   $2 Homo_sapiens_assembly38.fasta
#   $3 外显子 interval 文件
#   $4 af-only-gnomad.hg38.vcf.gz
#   环境变量（必填）DBSNP、KNOWN_INDELS（Mills_and_1000G）；可选 OUT(wes)、THREADS(8)
#
# 【输出】  <OUT>/ 下 ubam/  bam/  pon/  vcf/
#
# 【步骤】
#   步骤 1  逐样本预处理：FASTQ → uBAM → 比对合并 → 标重复 → 排序 → BQSR
#   步骤 2  每种正常样本来源建一个 PON（如 tissue 一个、swab 一个）
#   步骤 3  肿瘤样本调变异并过滤
#   （PON = Panel of Normals，正常样本面板，用来滤掉技术性假阳性；
#     BQSR = 碱基质量分数重校正）
#
# 【配对规则】  有配对正常样本 → 用配对正常，不再叠加 PON
#              没有配对       → 仅肿瘤模式 + 同来源的 PON
#
# 【当年记录的经验】
#   FASTQ → uBAM 一次一个样本（省磁盘）；BWA 分批跑（避免 JVM 内存溢出）；
#   PON 按组织来源分开建。
#
# 【说明】  当时在 BBSR 通过 R 包装脚本跑 Cromwell WDL，那些包装没有保存；
#   本脚本直接调用同样的 GATK 工具（GATK 4.1.1）。
#
# 【2020 类肿瘤项目的后续要求】（Ban）记录 FilterMutectCalls 参数，注释表保留 NLOD/TLOD 列
#
# 【来源】 original_recovered/05_WES_GATK4_Mutect2_ANNOVAR/Analysis_WES-matched-normal-2020-09-09.md
# =============================================================================


set -euo pipefail
S=${1:?samples.tsv}
REF=${2:?Homo_sapiens_assembly38.fasta}
IV=${3:?exome intervals}
GNOMAD=${4:?af-only-gnomad.hg38.vcf.gz}
DBSNP=${DBSNP:?dbsnp vcf}
KNOWN_INDELS=${KNOWN_INDELS:?Mills_and_1000G vcf}
OUT=${OUT:-wes}
T=${THREADS:-8}
mkdir -p "$OUT"/{ubam,bam,pon,vcf}


# 步骤 1 · 逐样本预处理 -------------------------------------------------------

while IFS=$'\t' read -r s r1 r2 role mn pg; do
  [[ -z "$s" || "$s" == \#* ]] && continue

  # 1a. FASTQ → 未比对 BAM（带样本名和平台信息）
  gatk FastqToSam -F1 "$r1" -F2 "$r2" -O "$OUT/ubam/$s.u.bam" -SM "$s" -RG "$s" -PL ILLUMINA

  # 1b. uBAM → FASTQ → bwa mem → 与 uBAM 合并（管道，不落中间文件）
  gatk SamToFastq -I "$OUT/ubam/$s.u.bam" -F /dev/stdout --INTERLEAVE true \
   | bwa mem -K 100000000 -p -t "$T" -Y "$REF" /dev/stdin \
   | gatk MergeBamAlignment -ALIGNED /dev/stdin -UNMAPPED "$OUT/ubam/$s.u.bam" -R "$REF" -O "$OUT/bam/$s.merged.bam" \
       --SORT_ORDER unsorted --ATTRIBUTES_TO_RETAIN X0 --CLIP_ADAPTERS false --MAX_INSERTIONS_OR_DELETIONS -1

  # 1c. 标重复（queryname 序），再按坐标排序
  gatk MarkDuplicates -I "$OUT/bam/$s.merged.bam" -O "$OUT/bam/$s.md.bam" -M "$OUT/bam/$s.md.txt" --ASSUME_SORT_ORDER queryname
  gatk SortSam -I "$OUT/bam/$s.md.bam" -O "$OUT/bam/$s.sorted.bam" -SO coordinate --CREATE_INDEX true

  # 1d. BQSR
  gatk BaseRecalibrator -I "$OUT/bam/$s.sorted.bam" -R "$REF" -L "$IV" --known-sites "$DBSNP" --known-sites "$KNOWN_INDELS" -O "$OUT/bam/$s.recal.table"
  gatk ApplyBQSR -I "$OUT/bam/$s.sorted.bam" -R "$REF" -bqsr "$OUT/bam/$s.recal.table" -O "$OUT/bam/$s.bam"
done < "$S"


# 步骤 2 · 建 PON -------------------------------------------------------------

for pg in $(awk -F'\t' '$4=="normal"{print $6}' "$S" | sort -u); do
  args=()
  # 该来源的每个正常样本先单独 call
  for s in $(awk -F'\t' -v g="$pg" '$4=="normal" && $6==g {print $1}' "$S"); do
    gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" -L "$IV" --max-mnp-distance 0 -O "$OUT/pon/$s.vcf.gz"
    args+=(-V "$OUT/pon/$s.vcf.gz")
  done
  # 合并成 PON
  gatk GenomicsDBImport -R "$REF" -L "$IV" --genomicsdb-workspace-path "$OUT/pon/db_$pg" "${args[@]}"
  gatk CreateSomaticPanelOfNormals -R "$REF" --germline-resource "$GNOMAD" -V "gendb://$OUT/pon/db_$pg" -O "$OUT/pon/pon_$pg.vcf.gz"
done


# 步骤 3 · 肿瘤样本调变异 -----------------------------------------------------

while IFS=$'\t' read -r s r1 r2 role mn pg; do
  [[ "$role" != tumor ]] && continue
  # 配对正常 或 PON，二选一
  if [[ "$mn" != NA ]]; then
    extra=(-I "$OUT/bam/$mn.bam" -normal "$mn")
  else
    extra=(--panel-of-normals "$OUT/pon/pon_$pg.vcf.gz")
  fi
  gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" "${extra[@]}" --germline-resource "$GNOMAD" -L "$IV" -O "$OUT/vcf/$s.unfiltered.vcf.gz"
  gatk FilterMutectCalls -R "$REF" -V "$OUT/vcf/$s.unfiltered.vcf.gz" -O "$OUT/vcf/${s}_filtered.vcf.gz"
done < "$S"
