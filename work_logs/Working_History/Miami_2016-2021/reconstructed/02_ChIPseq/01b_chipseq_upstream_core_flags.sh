#!/usr/bin/env bash
# =============================================================================
# 02_ChIPseq / 01b  --  ChIP-seq 上游（核心平台版本，带逐条参数；ENCODE 风格）
# =============================================================================
#
# 【目标】  FASTQ → 过滤后 BAM → peak → 重复间 IDR 一致性 peak
#
# 【在流程中的位置】
#   FASTQ → 【01b 本脚本】 → peaks → 03_consensus_peaks_deseq2_homer.R
#
# 【项目与归属】
#   Leclerc AMPK 项目（CN2 细胞；HA、INTS11、TAF1、RNAPII、H3K4me3、H3K27ac；2020-01）。
#   上游是 Daniel Karl 做的，不是 ZG；ZG 做全部下游 (03)。
#
# 【输入】
#   $1 samples.tsv   样本 <TAB> fastq.gz <TAB> 对照样本(或 NA) <TAB> 重复组名(或 NA)
#                    同一组名的样本进 IDR
#   $2 GRCh38_no_alt 的 BWA 索引
#   $3 blacklist.bed.gz
#   $4 输出目录（默认 chip）
#   环境变量：THREADS(16)  GSIZE(hs)
#
# 【输出】  <OUT>/ 下 trim/  bam/  peaks/  idr/  qc/
#
# 【步骤】
#   步骤 1  逐样本：cutadapt → (fastq-screen) → bwa aln → 过滤 → 标记并去除重复 → 链相关 QC
#   步骤 2  逐样本：MACS2（宽松阈值）→ 去黑名单 → 取前 30 万
#   步骤 3  每个重复组：IDR < 0.05
#   （IDR = Irreproducible Discovery Rate，重复间不可重复发现率）
#
# 【依据】  报告 "Guy-ChipSeq-2021-12-28-1.docx" 4.1 节 "Command used by Daniel"，
#   参数照抄：cutadapt 1.15、bwa 0.7.17、fastq-screen 0.11.3、samtools 1.3、
#   picard、phantompeakqualtools 1.2、macs2 2.1.1.20160309、黑名单 ENCSR636HFF、IDR 1.2。
#   参考 GRCh38_no_alt_analysis_set_GCA_000001405.15。报告中的质控声明：
#   可用读段 > 20 M，比对率 > 96%。循环、文件名、IDR 调用形式是重建的。
#
# 【用法】  bash 01b_chipseq_upstream_core_flags.sh chip.tsv GRCh38_noalt_bwa hg38_blacklist.bed.gz chip
# =============================================================================


set -euo pipefail
SAMPLES=${1:?samples.tsv}
BWA_IDX=${2:?bwa index of GRCh38_no_alt}
BLACKLIST=${3:?blacklist.bed.gz}
OUT=${4:-chip}
T=${THREADS:-16}
GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{trim,bam,peaks,idr,qc}


# 步骤 1 · 比对与过滤 ---------------------------------------------------------

while IFS=$'\t' read -r s fq ctl grp; do
  [[ -z "$s" || "$s" == \#* ]] && continue

  # 去接头与 NextSeq 的 polyG 尾；短于 18 bp 丢弃
  cutadapt --nextseq-trim=20 -m 18 -a AGATCGGAAGAGC -o "$OUT/trim/$s.fq.gz" "$fq" > "$OUT/qc/$s.cutadapt.log"

  # 污染筛查（装了才跑）
  command -v fastq_screen >/dev/null && fastq_screen --aligner bowtie2 --subset 100000 --outdir "$OUT/qc" "$OUT/trim/$s.fq.gz" || true

  # bwa aln：seed 32，末端质量裁剪 5
  bwa aln -l 32 -q 5 -k 2 -t "$T" "$BWA_IDX" "$OUT/trim/$s.fq.gz" > "$OUT/bam/$s.sai"
  # -F 1804: 去掉未比对 / 次要比对 / 质控失败 / 重复等；-q 30: MAPQ 过滤
  bwa samse "$BWA_IDX" "$OUT/bam/$s.sai" "$OUT/trim/$s.fq.gz" | samtools view -b -F 1804 -q 30 - | samtools sort -@ 4 -o "$OUT/bam/$s.filt.bam" -

  # 先标记重复，再过滤掉（1804 含 1024 = duplicate 标志）
  picard MarkDuplicates I="$OUT/bam/$s.filt.bam" O="$OUT/bam/$s.dupmark.bam" M="$OUT/qc/$s.dup.txt" VALIDATION_STRINGENCY=LENIENT REMOVE_DUPLICATES=false
  samtools view -b -F 1804 "$OUT/bam/$s.dupmark.bam" > "$OUT/bam/$s.HQ.bam"
  samtools index "$OUT/bam/$s.HQ.bam"

  # 链交叉相关 QC（NSC / RSC，装了才跑）
  command -v run_spp.R >/dev/null && Rscript "$(command -v run_spp.R)" -c="$OUT/bam/$s.HQ.bam" -savp -out="$OUT/qc/$s.spp.qc" || true
done < "$SAMPLES"


# 步骤 2 · 找 peak -------------------------------------------------------------
# 阈值故意放宽 (p 0.01)，因为后面靠 IDR 筛选

while IFS=$'\t' read -r s fq ctl grp; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  C=()                                       # 对照参数（有 input 时）
  [[ "$ctl" != NA ]] && C=(-c "$OUT/bam/$ctl.HQ.bam")
  [[ "$ctl" == NA && "$grp" == NA ]] && continue      # input 样本本身不找 peak

  macs2 callpeak -t "$OUT/bam/$s.HQ.bam" "${C[@]}" -f BAM -g "$GSIZE" -n "$s" -p 0.01 --nomodel --shift 0 --outdir "$OUT/peaks"
  # 去黑名单区域，按第 8 列 (-log10 p) 排序取前 300000
  bedtools intersect -v -a "$OUT/peaks/${s}_peaks.narrowPeak" -b "$BLACKLIST" | sort -k8,8gr | head -n 300000 > "$OUT/peaks/$s.filt.narrowPeak"
done < "$SAMPLES"


# 步骤 3 · 重复间 IDR ----------------------------------------------------------
# 报告中 TAF1、HA、RNAP2、INTS11 的重叠分析用 IDR < 0.05

for grp in $(awk -F'\t' '!/^#/ && $4!="NA"{print $4}' "$SAMPLES" | sort -u); do
  mapfile -t reps < <(awk -F'\t' -v g="$grp" '$4==g{print $1}' "$SAMPLES")
  [[ ${#reps[@]} -lt 2 ]] && { echo "$grp: single replicate -> no IDR, use filtered MACS2 peaks"; continue; }
  # 只用前两个重复
  idr --samples "$OUT/peaks/${reps[0]}.filt.narrowPeak" "$OUT/peaks/${reps[1]}.filt.narrowPeak" --input-file-type narrowPeak \
      --rank p.value --soft-idr-threshold 0.05 --output-file "$OUT/idr/$grp.idr.narrowPeak" --plot
  # 第 12 列 = -log10(global IDR)
  awk '$12 >= -log(0.05)/log(10)' "$OUT/idr/$grp.idr.narrowPeak" > "$OUT/idr/$grp.IDR0.05.narrowPeak"
done
