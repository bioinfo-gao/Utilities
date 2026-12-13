#!/usr/bin/env bash
# =============================================================================
# 06_motif_MEME_FIMO / 01  --  从头发现 motif，再扫描序列统计含 motif 的比例
# =============================================================================
#
# 【目标】
#   比较上调 / 不变 / 下调三组基因的序列里，发现的 motif 出现比例是否不同。
#   用于 David Ho 实验室 #130 项目（eIF5B pSILAC 的 5'UTR、SMC1 峰顶），
#   以及 Miyoung Shin 的 EZH2 基因（2017-2018）。
#
# 【在流程中的位置】
#   序列提取（峰顶 ±50 bp 或 5'UTR；Motif_analysis_ZG1.Rmd / feature_id3.R）
#   → seq.{up,no_change,down}.fa → 【01 本脚本】
#
# 【输入】  当前目录下 seq.up.fa, seq.no_change.fa, seq.down.fa
#           环境变量 HOCOMOCO = HOCOMOCOv10_HUMAN_mono_meme_format.meme
# 【输出】  meme_<组>/, memechip_<组>/, fimo_<组>/, motif_fraction.tsv
#
# 【步骤】  对每组：
#   步骤 1  去掉 <= 20 nt 的序列
#   步骤 2  MEME 从头发现（zoops：每条序列 0 或 1 次；不用数据库）
#   步骤 3  MEME-ChIP 与 HOCOMOCO 数据库比对
#   步骤 4  FIMO 用发现的 motif 扫描
#   步骤 5  含 motif 的序列比例
#
# 【当年结果】  up 1344/3024 = 44.4 %，no change 101/4141 = 2.4 %，down 137/1739 = 7.9 %
#
# 【用法】  HOCOMOCO=/path/HOCOMOCO.meme bash 01_meme_fimo.sh
#
# 【来源】 original_recovered/02_Motif_MEME_FIMO/David_Ho/Note_for_procedure
# =============================================================================


set -euo pipefail
DB=${HOCOMOCO:?HOCOMOCOv10_HUMAN_mono_meme_format.meme}

for set in up no_change down; do
  fa=seq.$set.fa                                  # 该组的 FASTA

  # 步骤 1：太短的序列放不下 motif
  seqkit seq -m 21 "$fa" > seq.$set.min21.fa

  # 步骤 2：最多 3 个 motif，最小宽度 8
  meme seq.$set.min21.fa -dna -oc meme_$set -mod zoops -minw 8 -maxsize 600000 -nmotifs 3

  # 步骤 3：与已知转录因子 motif 比对
  meme-chip -oc memechip_$set -db "$DB" seq.$set.min21.fa -spamo-skip -fimo-skip

  # 步骤 4：扫描。直接用 meme.txt（代替当年手工导出 "minimal MEME" 格式）
  fimo --oc fimo_$set meme_$set/meme.txt seq.$set.min21.fa

  # 步骤 5：分母 = 序列总数，分子 = 至少有一个命中的序列数
  n_tot=$(grep -c '>' seq.$set.min21.fa)
  n_hit=$(awk -F'\t' 'NR>1 && $0!~/^#/ && NF>3 {print $3}' fimo_$set/fimo.tsv | sort -u | wc -l)
  awk -v s=$set -v h=$n_hit -v t=$n_tot 'BEGIN{printf "%s\t%d/%d\t%.1f%%\n", s, h, t, 100*h/t}'
done | tee motif_fraction.tsv                     # 三组结果汇总到一个表
