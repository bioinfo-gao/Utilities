#!/usr/bin/env bash
# =============================================================================
# 03_ATACseq / 01  --  ATAC-seq 上游（ENCODE 流程的调用脚本）
# =============================================================================
#
# 【目标】  小鼠 Treg ATAC-seq（Moro/Malek 实验室；IL-2 / FP / PBS，0.75 h 与 16 h；
#           后续还有 IL-33 和 SLE 样本），在 Pegasus 集群上跑
#
# 【在流程中的位置】
#   FASTQ → 【01 本脚本】 → BAM、peaks → 02 计数差异 / 03 峰集精简
#
# 【输入】  $1 FASTQ 目录（<样本>_R1 / _R2）   $2 输出目录
#           环境变量 SPECIES(mm10)  THREADS(8)
# 【输出】  <OUT>/<样本>/
#
# 【流程内部做的事】（本脚本只负责逐样本调用 atac.bds）
#   cutadapt → bowtie2 → 过滤（MAPQ、去重、去 chrM）→ Tn5 位移 (+4/-5)
#   → MACS2 → IDR / 伪重复重叠 → 去黑名单
#
# 【归属】  上游是 ENCODE/Kundaje 的 atac_dnase_pipelines (BigDataScript)，外面包了
#   Aimin Yan 起头的 AtacSeq R 包；ZG 在 2018-04 至 2021-12 间运行和扩展
#   （据本人口述，无 git 历史）。调用方式照该包 README。
#
# 【用法】  bash 01_atac_upstream.sh fastq_dir out
#           今天重做可直接用：nf-core/atacseq --genome GRCm38 --input samplesheet.csv
# =============================================================================


set -euo pipefail
FQ_DIR=${1:?fastq dir with <sample>_R1/_R2}
OUT=${2:?out}
SPECIES=${SPECIES:-mm10}

# 每个 R1 文件一个样本
for r1 in "$FQ_DIR"/*_R1*.fastq.gz; do
  s=$(basename "$r1" | sed 's/_R1.*//')      # 样本名 = 文件名中 _R1 之前的部分
  r2=${r1/_R1/_R2}                           # 配对的 R2
  bds atac.bds -species "$SPECIES" -nth "${THREADS:-8}" -title "$s" -out_dir "$OUT/$s" -fastq1_1 "$r1" -fastq1_2 "$r2" -auto_detect_adapter
done
