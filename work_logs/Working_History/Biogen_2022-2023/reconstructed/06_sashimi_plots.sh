#!/usr/bin/env bash
# Sashimi plots for genes of interest with ggsashimi (https://github.com/guigolab/ggsashimi).
# From install_and_run_ggsashimi_plot_short.sh (2023): used to show the HTT poison-exon region per compound and
# to answer "why was HTT not called a DSG"; parameters below are the ones that gave readable figures.
# Install once:  git clone https://github.com/guigolab/ggsashimi.git && mamba install -c bioconda pysam  (+ R ggplot2, data.table, gridExtra)
# bams.tsv (no header):  <label> <TAB> <path/to/sample.bam> <TAB> <group>      e.g. DMSO_1  /x/DMSO-1.bam  DMSO
# palette.txt: one colour per group, first column (R names or hex)
set -euo pipefail
GTF=${GTF:?set GTF=annotation.gtf}; BAMS=${1:?bams.tsv}; REGION=${2:?chr:start-end}; OUT=${3:-sashimi}
python ggsashimi.py -b "$BAMS" -c "$REGION" -g "$GTF" \
  -M 2 -C 3 -O 3 -A mean_j --shrink --alpha 0.2 \
  --base-size 16 --ann-height 1 --height 3 --width 18 -P palette.txt -o "$OUT"
# Example used at the time (GRCh38 HTT exon 49/50 neighbourhood):  REGION=chr4:3211709-3214200
# -M 2: draw junctions with >=2 reads;  -C 3 / -O 3: colour and overlay by the 3rd column (group);  -A mean_j: mean coverage per group
