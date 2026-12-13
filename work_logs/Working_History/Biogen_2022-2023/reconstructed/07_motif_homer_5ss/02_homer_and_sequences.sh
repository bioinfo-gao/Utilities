#!/usr/bin/env bash
# =============================================================================
# 07_motif_homer_5ss / 第 2 步  --  HOMER 从头 motif 富集 + 提取位点序列
# =============================================================================
#
# 【目标】
#   问：被化合物影响的外显子，其 5' 剪接位点是否共享某种序列？
#   阳性对照预期：SMN2 类剪接调节剂应富集 GA|GUAAG 样位点（GAGTAAG）。
#
# 【在流程中的位置】
#   01_make_bed_from_rmats_SE.py 生成的 BED → 【本脚本】
#
# 【输入】
#   $1  BED 目录（第 1 步的输出目录）
#   $2  HOMER 基因组（hg38 或 genome.fa）
#   $3  genome.fa（给 bedtools 取序列）
#   环境变量 THREADS，默认 8
#
# 【输出】 写到当前目录
#   res.02.homer/homer_<对比>/   HOMER 结果与前 5 个 motif 汇总
#   res.04.sequence/<对比>.txt   三列：坐标、序列、基因名
#
# 【步骤】 对每个对比的前景 BED：
#   步骤 1  findMotifsGenome.pl（背景 = 随机外显子）
#   步骤 2  汇总前 5 个 motif
#   步骤 3  导出每个位点的原始序列
#
# 【来源】 run.02.homer.qsub、sub.02.collect_top_motifs.bash、
#          ZG_run.04.from_bed_to_sequence.bash（2023）
# =============================================================================


set -euo pipefail
BED_DIR=${1:?bed dir}
GENOME=${2:?hg38 or genome.fa}
FASTA=${3:?genome.fa for bedtools}
THREADS=${THREADS:-8}

BG=$BED_DIR/nearExon_matchedbG_window_10.bed
mkdir -p res.02.homer res.04.sequence

for fin in "$BED_DIR"/*_rmats_SE.bed; do
  base=$(basename "$fin" .bed)
  od=res.02.homer/homer_$base

  # 步骤 1：motif 富集。-rna 按 RNA 链分析；-len 找 7-10 nt；-S 10 报 10 个
  findMotifsGenome.pl "$fin" "$GENOME" "$od" -rna -preparsedDir "$od/preparsed" -S 10 -len 7,8,9,10 -bg "$BG" -p "$THREADS"

  # 步骤 2：前 5 个 motif 合成一个文件（不足 5 个时忽略报错）
  cat "$od"/homerResults/motif{1..5}.motif > "$od/1.${base}_motif_top5_collected.txt" 2>/dev/null || true

  # 步骤 3：按链取序列（-s：负链取反向互补）。
  # 两次 getfasta 分别得到"坐标+序列"和"基因名"，再左右拼起来
  paste <(bedtools getfasta -s -fi "$FASTA" -bed "$fin" -tab) <(bedtools getfasta -s -name -fi "$FASTA" -bed "$fin" -tab | cut -f1) \
    > res.04.sequence/$base.txt
done
