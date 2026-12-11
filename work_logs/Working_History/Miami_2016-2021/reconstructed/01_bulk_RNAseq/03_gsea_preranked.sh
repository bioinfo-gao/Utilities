#!/usr/bin/env bash
# GSEA pre-ranked on the Wald-statistic .rnk files (Miami Methods text: MSigDB canonical pathways, 1,330 sets, FDR q < 0.25).
# Uses the Broad GSEA command-line tool (gsea-cli.sh, GSEA >= 4). IPA (Ingenuity) upstream-regulator/pathway analysis was run
# in the IPA web application on the same DE tables -- not scriptable, so it is only listed here.
set -euo pipefail
RNK=${1:?x.rnk}; GMT=${2:?c2.cp.v*.symbols.gmt}; OUT=${3:-gsea_out}
gsea-cli.sh GSEAPreranked -rnk "$RNK" -gmx "$GMT" -collapse No_Collapse -mode Max_probe -norm meandiv \
  -nperm 1000 -scoring_scheme weighted -set_max 500 -set_min 15 -rnd_seed 149 \
  -rpt_label "$(basename "$RNK" .rnk)" -create_svgs false -plot_top_x 30 -out "$OUT"
# Significance used in reports: FDR q < 0.25 (GSEA convention), NES sign = direction relative to the first group.
# Added 2026-12-08 from recovered originals (original_recovered/10_email_forwards_2022-01/):
#  - Core SOP (James Ban, Pipeline_rnaseq_III.html, 2016): GSEA 2.2.2 via GSEA_batch.R / GSEA_summary.R wrappers; > 6 samples per
#    group -> phenotype permutation (.gct + .cls), otherwise gene-set permutation on a pre-ranked list; summary at FDR 0.25,
#    top-15 bar charts, pathway heatmap across comparisons. (The two wrapper R files themselves were not recovered.)
#  - Juan 2021-08 report: GSEA 4.1.0 pre-ranked (pair-matched samples), MSigDB 7.4: Hallmark, C2:CP, C6 oncogenic.
#  - IPA cut-offs actually used: |log2FC| > 0.585 & FDR < 0.01 (Dunfa 2021; looser cut-offs when needed to stay < 8000 genes),
#    |log2FC| > 0.585 & q < 0.1 (Juan 2021), baseMean >= 20 & |log2FC| >= 1 & FDR <= 0.01 (Moro et al.); core SOP default
#    log2FC 0.585 with p or FDR 0.05.  In-R alternative: 05_fgsea_msigdbr.R.
