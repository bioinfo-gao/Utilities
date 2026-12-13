#!/usr/bin/env bash
# =============================================================================
# 01_bulk_RNAseq / 01  --  bulk RNA-seq 上游：FASTQ → 每样本基因计数
# =============================================================================
#
# 【目标】  迈阿密 BBSR 核心平台的标准上游流程（2017-2021）
#
# 【在流程中的位置】
#   FASTQ → 【01 本脚本】 → Count/STAR_<样本>.count → 02_deseq2_two_group.R
#
# 【输入】
#   $1 samples.tsv   样本名 <TAB> R1.fastq.gz <TAB> R2.fastq.gz（单端时 R2 留空）
#   $2 STAR 索引目录
#   $3 GTF
#   $4 输出目录（默认当前目录）
#   环境变量：THREADS(16)  STRAND(0)  ADAPTERS  TRIM_STEPS
#
# 【输出】  <OUT>/ 下 fastqc/  trim/  bam/  Count/  multiqc/
#
# 【步骤】  对每个样本：
#   步骤 1  FastQC          原始读段质控
#   步骤 2  Trimmomatic     去接头、切低质量末端（双端/单端两个分支）
#   步骤 3  STAR            比对，输出按坐标排序的 BAM 并建索引
#   步骤 4  featureCounts   按 gene_id 计数
#   全部样本完成后：
#   步骤 5  MultiQC         汇总质控报告
#
# 【哪些有原始依据】
#   版本号照抄 ZG 写给客户的 Methods：Trimmomatic 0.32、STAR 2.5.0、
#   featureCounts 1.5.0、MultiQC 1.7（Dunfa 2021-04 / Juan 2021-08；Moro et al. 2020）。
#   没有保存下来：Trimmomatic 参数串和 STAR 参数 —— 下面用的是
#   Trimmomatic 手册的 PE 示例和 STAR 默认值（重建）。
#   证据见 original_recovered/10_email_forwards_2022-01/c_*。
#
# 【用法】  bash 01_align_count_STAR_featureCounts.sh samples.tsv STAR_index genes.gtf out
# =============================================================================


# 步骤 0 · 参数 ---------------------------------------------------------------

set -euo pipefail
SAMPLES=${1:?samples.tsv}
STAR_INDEX=${2:?STAR index}
GTF=${3:?gtf}
OUT=${4:-.}
T=${THREADS:-16}
STRAND=${STRAND:-0}                  # featureCounts -s: 0 无链特异, 1 正向, 2 反向
ADAPTERS=${ADAPTERS:-TruSeq3-PE.fa}
# 接头裁剪；首尾质量 < 3 切掉；4 bp 滑窗均值 < 15 处截断；短于 36 bp 丢弃
TRIM_STEPS=${TRIM_STEPS:-"ILLUMINACLIP:${ADAPTERS}:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36"}
mkdir -p "$OUT"/{fastqc,trim,bam,Count}


# 步骤 1-4 · 逐样本 -----------------------------------------------------------

while IFS=$'\t' read -r s r1 r2; do
  [[ -z "$s" || "$s" == \#* ]] && continue          # 跳过空行和注释行

  # 步骤 1：质控
  fastqc -t 4 -o "$OUT/fastqc" "$r1" ${r2:+"$r2"}

  # 步骤 2：裁剪。IN 记下后续要比对的文件（双端时不用 unpaired 部分）
  if [[ -n "${r2:-}" ]]; then
    trimmomatic PE -threads "$T" "$r1" "$r2" "$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R1.unpaired.fq.gz" \
      "$OUT/trim/${s}_R2.fq.gz" "$OUT/trim/${s}_R2.unpaired.fq.gz" $TRIM_STEPS 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R2.fq.gz")
  else
    # 单端时接头文件名换成 SE 版
    trimmomatic SE -threads "$T" "$r1" "$OUT/trim/${s}_R1.fq.gz" ${TRIM_STEPS/TruSeq3-PE/TruSeq3-SE} 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz")
  fi

  # 步骤 3：比对
  STAR --runThreadN "$T" --genomeDir "$STAR_INDEX" --readFilesIn "${IN[@]}" --readFilesCommand zcat \
       --outSAMtype BAM SortedByCoordinate --outFileNamePrefix "$OUT/bam/${s}_"
  samtools index "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"

  # 步骤 4：计数。双端加 -p；输出名 STAR_<样本>.count 是 02 脚本认的格式
  featureCounts -T "$T" ${r2:+-p} -s "$STRAND" -g gene_id -a "$GTF" -o "$OUT/Count/STAR_${s}.count" \
       "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
done < "$SAMPLES"


# 步骤 5 · 汇总质控 -----------------------------------------------------------

multiqc -o "$OUT/multiqc" "$OUT"

# 公共数据（Juan 2021, GSE94919）：先 fastq-dump <SRR>（SRA-tools 2.4.0），再走同样步骤
