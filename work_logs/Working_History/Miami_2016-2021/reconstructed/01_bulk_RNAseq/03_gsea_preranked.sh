#!/usr/bin/env bash
# =============================================================================
# 01_bulk_RNAseq / 03  --  GSEA pre-ranked（Broad 命令行版）
# =============================================================================
#
# 【目标】  对 02 的 .rnk 排序表做通路富集
#
# 【在流程中的位置】
#   02_deseq2_two_group.R 的 *.rnk → 【03 本脚本】
#   R 内的替代做法见 05_fgsea_msigdbr.R
#
# 【输入】
#   $1  x.rnk（基因 <TAB> Wald 统计量）
#   $2  GMT 基因集，如 c2.cp.v*.symbols.gmt
#   $3  输出目录（默认 gsea_out）
#
# 【输出】  GSEA 标准报告目录
#
# 【判读】  FDR q < 0.25 视为显著（GSEA 惯例）；NES 正负 = 相对第一组的方向
#
# 【用法】  bash 03_gsea_preranked.sh X_vs_Y.rnk c2.cp.v7.4.symbols.gmt gsea_out
#
# 【当时的实际做法】（原件见 original_recovered/10_email_forwards_2022-01/）
#   * Methods 原文：MSigDB canonical pathways 1,330 个基因集，FDR q < 0.25
#   * 核心 SOP（James Ban, 2016）：GSEA 2.2.2 + GSEA_batch.R / GSEA_summary.R 包装
#     （两个包装脚本没找回）；每组 > 6 样本用表型置换，否则对排序表做基因集置换；
#     汇总取 FDR 0.25，画前 15 柱图和跨比较通路热图
#   * Juan 2021-08 报告：GSEA 4.1.0 pre-ranked（配对样本），MSigDB 7.4 的
#     Hallmark、C2:CP、C6
#   * IPA（网页工具，无法脚本化）在同一批 DE 表上做。当时用过的阈值：
#     |log2FC|>0.585 且 FDR<0.01（Dunfa 2021；需控制在 8000 基因内时放宽）
#     |log2FC|>0.585 且 q<0.1（Juan 2021）
#     baseMean>=20 且 |log2FC|>=1 且 FDR<=0.01（Moro et al.）
#     核心 SOP 默认：log2FC 0.585，p 或 FDR 0.05
# =============================================================================


set -euo pipefail
RNK=${1:?x.rnk}
GMT=${2:?c2.cp.v*.symbols.gmt}
OUT=${3:-gsea_out}

# -collapse No_Collapse   rnk 里已经是基因名，不做探针合并
# -nperm 1000             置换次数
# -set_max / -set_min     只测 15-500 个基因的基因集
# -rnd_seed 149           固定种子，结果可复现
gsea-cli.sh GSEAPreranked -rnk "$RNK" -gmx "$GMT" -collapse No_Collapse -mode Max_probe -norm meandiv \
  -nperm 1000 -scoring_scheme weighted -set_max 500 -set_min 15 -rnd_seed 149 \
  -rpt_label "$(basename "$RNK" .rnk)" -create_svgs false -plot_top_x 30 -out "$OUT"
