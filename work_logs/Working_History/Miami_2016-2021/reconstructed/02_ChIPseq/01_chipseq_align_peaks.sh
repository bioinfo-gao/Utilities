#!/usr/bin/env bash
# =============================================================================
# 02_ChIPseq / 01  --  ChIP-seq 上游（Briegel 实验室 LBH 项目版本）
# =============================================================================
#
# 【目标】  FASTQ → BAM → peak + bigWig 轨道
#
# 【在流程中的位置】
#   FASTQ → 【01 本脚本】 → BAM、peaks → 02_diffbind_annotate_overlap.R
#   （另一套上游见 01b：核心平台给 Leclerc 项目用的参数）
#
# 【输入】
#   $1 samples.tsv   样本 <TAB> fastq(.gz) <TAB> input 对照样本(或 NA) <TAB> 标记类型(narrow|broad)
#   $2 BWA 索引前缀
#   $3 输出目录（默认 chip）
#   环境变量：THREADS(16)  GSIZE(hs)
#
# 【输出】  <OUT>/ 下 qc/  bam/  peaks/  bw/
#
# 【步骤】
#   步骤 1  FastQC + MultiQC
#   步骤 2  逐样本：BWA 比对 → 去重 → bigWig
#   步骤 3  逐样本找 peak：
#             narrow（H3K27Ac、转录因子 LBH）  MACS2
#             broad （H3K27me3）               SICER
#
# 【说明】
#   工具与版本照抄发给 Briegel 实验室的 Methods（2020-06 至 10，邮件 17e2e1a07b372d98）：
#   FastQC 0.11.4、MultiQC 1.7、BWA 0.7.17 (hg38)、samtools 1.3、MACS2 2.1.1、
#   SICER 0.1.1。邮件里没有具体参数，下面用各工具常规值（重建）。
#
# 【注意】  步骤 3 要在步骤 2 全部完成后跑，因为需要对照样本的 BAM。
#
# 【用法】  bash 01_chipseq_align_peaks.sh samples.tsv bwa_index_prefix chip
# =============================================================================


set -euo pipefail
SAMPLES=${1:?samples.tsv}
BWA_IDX=${2:?bwa index prefix}
OUT=${3:-chip}
T=${THREADS:-16}
GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{qc,bam,peaks,bw}


# 步骤 1 · 原始读段质控 -------------------------------------------------------

cut -f2 "$SAMPLES" | grep -v '^#' | xargs fastqc -t 4 -o "$OUT/qc"
multiqc -o "$OUT/qc" "$OUT/qc"


# 步骤 2 · 比对、去重、轨道 ---------------------------------------------------

while IFS=$'\t' read -r s fq ctl mark; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  bwa mem -t "$T" "$BWA_IDX" "$fq" | samtools sort -@ 4 -o "$OUT/bam/$s.sorted.bam" -
  samtools markdup -r -@ 4 "$OUT/bam/$s.sorted.bam" "$OUT/bam/$s.bam"      # -r: 删除重复读段
  samtools index "$OUT/bam/$s.bam"
  bamCoverage -b "$OUT/bam/$s.bam" -o "$OUT/bw/$s.bw" --normalizeUsing CPM -p "$T"   # IGV 用，按 CPM 归一化
done < "$SAMPLES"


# 步骤 3 · 找 peak -------------------------------------------------------------

while IFS=$'\t' read -r s fq ctl mark; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  # 有 input 对照时拼出 MACS2 (MC) 与 SICER (SC) 的 -c 参数
  MC=""
  SC=""
  if [[ "$ctl" != NA ]]; then
    MC="-c $OUT/bam/$ctl.bam"
    SC="-c $OUT/peaks/$ctl.bed"
  fi

  if [[ "$mark" == narrow ]]; then
    macs2 callpeak -t "$OUT/bam/$s.bam" $MC -f BAM -g "$GSIZE" -n "$s" -q 0.05 --outdir "$OUT/peaks"
  else
    # 宽峰。原版 SICER 0.1.1（window 200、gap 600、FDR 0.01），这里用 SICER2 的 sicer 命令
    # SICER 只吃 BED，先转格式
    bedtools bamtobed -i "$OUT/bam/$s.bam" > "$OUT/peaks/$s.bed"
    [[ "$ctl" != NA ]] && bedtools bamtobed -i "$OUT/bam/$ctl.bam" > "$OUT/peaks/$ctl.bed"
    sicer -t "$OUT/peaks/$s.bed" $SC -s hg38 -w 200 -g 600 -fdr 0.01 -o "$OUT/peaks"
  fi
done < "$SAMPLES"

# 公共数据一个样本有多个 run 时（如 GSE31755 的 MCF7 标记）先合并：
#   samtools merge out.bam run1.bam run2.bam
