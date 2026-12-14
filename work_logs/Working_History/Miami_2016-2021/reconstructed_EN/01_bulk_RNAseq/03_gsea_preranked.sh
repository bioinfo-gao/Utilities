#!/usr/bin/env bash
# =============================================================================
# 01_bulk_RNAseq / 03  --  GSEA pre-ranked (Broad command-line version)
# =============================================================================
#
# [Goal]  Pathway enrichment on the .rnk file from 02
#
# [Position in the workflow]
#   *.rnk from 02_deseq2_two_group.R → [03 this script]
#   For an in-R alternative see 05_fgsea_msigdbr.R
#
# [Input]
#   $1  x.rnk (gene <TAB> Wald statistic)
#   $2  GMT gene sets, e.g. c2.cp.v*.symbols.gmt
#   $3  output directory (default gsea_out)
#
# [Output]  standard GSEA report directory
#
# [Reading]  FDR q < 0.25 is significant (GSEA convention); sign of NES = direction relative to the first group
#
# [Usage]  bash 03_gsea_preranked.sh X_vs_Y.rnk c2.cp.v7.4.symbols.gmt gsea_out
#
# [What was actually done then] (originals in original_recovered/10_email_forwards_2022-01/)
#   * Methods text: MSigDB canonical pathways, 1,330 gene sets, FDR q < 0.25
#   * Core SOP (James Ban, 2016): GSEA 2.2.2 + GSEA_batch.R / GSEA_summary.R wrappers
#     (neither wrapper recovered); phenotype permutation if > 6 samples per group, else gene-set permutation on the ranked list;
#     summary at FDR 0.25, top-15 bar plot and cross-comparison pathway heatmap
#   * Juan 2021-08 report: GSEA 4.1.0 pre-ranked (paired samples), MSigDB 7.4
#     Hallmark, C2:CP, C6
#   * IPA (web tool, cannot be scripted) was run on the same DE table. Thresholds used then:
#     |log2FC|>0.585 and FDR<0.01 (Dunfa 2021; relaxed when needed to stay within 8000 genes)
#     |log2FC|>0.585 and q<0.1 (Juan 2021)
#     baseMean>=20, |log2FC|>=1 and FDR<=0.01 (Moro et al.)
#     Core SOP default: log2FC 0.585, p or FDR 0.05
# =============================================================================


set -euo pipefail
RNK=${1:?x.rnk}
GMT=${2:?c2.cp.v*.symbols.gmt}
OUT=${3:-gsea_out}

# -collapse No_Collapse   rnk already holds gene names; no probe collapsing
# -nperm 1000             number of permutations
# -set_max / -set_min     only gene sets with 15-500 genes
# -rnd_seed 149           fixed seed for reproducibility
gsea-cli.sh GSEAPreranked -rnk "$RNK" -gmx "$GMT" -collapse No_Collapse -mode Max_probe -norm meandiv \
  -nperm 1000 -scoring_scheme weighted -set_max 500 -set_min 15 -rnd_seed 149 \
  -rpt_label "$(basename "$RNK" .rnk)" -create_svgs false -plot_top_x 30 -out "$OUT"
