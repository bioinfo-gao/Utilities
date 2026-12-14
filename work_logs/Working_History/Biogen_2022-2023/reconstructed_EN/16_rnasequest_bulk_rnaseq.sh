#!/usr/bin/env bash
# Usage: 16_rnasequest_bulk_rnaseq.sh init <dnanexus_output_dir>
#        16_rnasequest_bulk_rnaseq.sh qc|run|publish <EA_dir/config.yml>
# Order: init (create project) -> qc (check covariates) -> fill compareInfo.csv by hand -> run (DESeq2) -> publish (QuickOmics)
# Upstream (web, cannot be scripted): FASTR -> select all samples -> Human.GRCh38.v34.l1_5.ERCC -> runs about 18 h
# compareInfo.csv template: 00_config/compareInfo.csv
#
# =============================================================================
# 16_rnasequest_bulk_rnaseq.sh  --  bulk RNA-seq: DNAnexus quantification → DESeq2 → QuickOmics
# =============================================================================
# (Lines 2-7 above are the usage text printed when arguments are wrong; keep them on the same line numbers)
#
# [Goal]  Record the call order for differential expression with the company pipeline
#
# [Credit]  RNASequest is a company pipeline (github.com/interactivereport/RNASequest);
#           this script is only the run order, not an implementation of it.
#
# [Position in the workflow]
#   DNAnexus RSEM output → [16 this script] → QuickOmics object → 17_deg_summary.R
#
# [Inputs and outputs of each step]
#   init     input: DNAnexus output directory; creates EA<date>_N/ (config.yml and an empty data/compareInfo.csv)
#   qc       PCA and "covariate vs group" checks; set covariates_adjust in config.yml if needed
#   run      differential analysis according to data/compareInfo.csv
#   publish  publish to ShinyOne / QuickOmics for the project team
# =============================================================================


set -euo pipefail
[ $# -eq 2 ] || { sed -n '2,7p' "$0"; exit 1; }      # Print lines 2-7 when arguments are insufficient

case $1 in
  init)
    EAinit "$2" ;;
  qc)
    EAqc "$2" ;;
  run)
    # Fill data/compareInfo.csv first.
    # Group_test / Group_ctrl must equal Treatment values of the sample table; only letters, digits, "_", "."
    csv="$(dirname "$2")/data/compareInfo.csv"
    # Safeguard: stop if the file has no DESeq2 / limma comparison row, to avoid an empty run
    [ "$(wc -l < "$csv")" -ge 1 ] && grep -q ',DESeq2,\|,limma' "$csv" || { echo "no comparison rows in $csv" >&2; exit 1; }
    EArun "$2" ;;
  publish)
    EApub "$2" ;;
  *)
    echo "unknown step: $1" >&2
    exit 1 ;;
esac
