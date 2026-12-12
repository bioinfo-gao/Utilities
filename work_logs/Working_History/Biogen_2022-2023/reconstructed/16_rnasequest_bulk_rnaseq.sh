#!/usr/bin/env bash
# Bulk RNA-seq: DNAnexus RSEM output -> RNASequest (QC, DESeq2) -> QuickOmics.
# RNASequest is the company pipeline (github.com/interactivereport/RNASequest); this is the run order only.
# Usage: 16_rnasequest_bulk_rnaseq.sh init <dnanexus_output_dir>
#        16_rnasequest_bulk_rnaseq.sh qc|run|publish <EA_dir/config.yml>
# Upstream (web UI, not scriptable here): FASTR -> select all samples -> Human.GRCh38.v34.l1_5.ERCC -> run (~18 h).
set -euo pipefail
[ $# -eq 2 ] || { sed -n '2,7p' "$0"; exit 1; }
case $1 in
  init)    EAinit "$2" ;;   # creates EA<date>_N/ with config.yml and an empty data/compareInfo.csv
  qc)      EAqc "$2" ;;     # PCA and covariate-vs-group checks; then set covariates_adjust in config.yml if needed
  run)     # fill data/compareInfo.csv first (template: 00_config/compareInfo.csv).
           # Group_test/Group_ctrl must equal sample-sheet Treatment values: letters, digits, "_" and "." only.
           csv="$(dirname "$2")/data/compareInfo.csv"
           [ "$(wc -l < "$csv")" -ge 1 ] && grep -q ',DESeq2,\|,limma' "$csv" || { echo "no comparison rows in $csv" >&2; exit 1; }
           EArun "$2" ;;
  publish) EApub "$2" ;;
  *)       echo "unknown step: $1" >&2; exit 1 ;;
esac
