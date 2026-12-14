#!/usr/bin/env bash
# =============================================================================
# 06_sashimi_plots.sh  --  sashimi plots of target gene regions
# =============================================================================
#
# [Goal]
#   Visual check of splicing conclusions: coverage tracks + junction arcs (with read counts), overlaid by group.
#   Used then to show the HTT poison exon region under each compound
#   and to answer "why HTT was not called a DSG".
#
# [Position in the workflow]
#   DSG list from 03 (or an expected gene is missing) → [06 this script] to inspect raw read evidence
#
# [Input]
#   Environment variable GTF   annotation file
#   $1 bams.tsv      three columns without header: label <TAB> BAM path <TAB> group, e.g. DMSO_1  /x/DMSO-1.bam  DMSO
#   $2 REGION        chr:start-end
#   $3 OUT           optional output prefix, default sashimi
#   The current directory also needs palette.txt: one color per group in column 1 (R color name or hex)
#
# [Output] <OUT>.pdf
#
# [Dependency] third-party tool ggsashimi, install once:
#   git clone https://github.com/guigolab/ggsashimi.git
#   mamba install -c bioconda pysam       (also needs R packages ggplot2, data.table, gridExtra)
#
# [Usage]
#   GTF=annotation.gtf bash 06_sashimi_plots.sh bams.tsv chr4:3211709-3214200 HTT
#   (the example region is around HTT exon 49/50 used then, GRCh38)
#
# [Source] install_and_run_ggsashimi_plot_short.sh (2023); the parameters below gave readable figures then
# =============================================================================


# Step 1 · Read arguments (stop if a required one is missing) ------------------

set -euo pipefail
GTF=${GTF:?set GTF=annotation.gtf}
BAMS=${1:?bams.tsv}
REGION=${2:?chr:start-end}
OUT=${3:-sashimi}


# Step 2 · Plot ----------------------------------------------------------------
#   -M 2          only junctions supported by >= 2 reads
#   -C 3  -O 3    color and overlay by column 3 of bams.tsv (group)
#   -A mean_j     mean coverage within group
#   --shrink      compress introns so exons are readable

python ggsashimi.py -b "$BAMS" -c "$REGION" -g "$GTF" \
  -M 2 -C 3 -O 3 -A mean_j --shrink --alpha 0.2 \
  --base-size 16 --ann-height 1 --height 3 --width 18 -P palette.txt -o "$OUT"
