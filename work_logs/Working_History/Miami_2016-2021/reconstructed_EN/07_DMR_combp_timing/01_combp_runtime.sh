#!/usr/bin/env bash
# =============================================================================
# 07_DMR_combp_timing / 01  --  run-time test of comb-p for differentially methylated regions (DMR)
# =============================================================================
#
# [Goal]
#   Run-time column of Table 3 in the DMR method comparison paper (Mallik et al., Brief Bioinform 2019);
#   ZG ran comb-p and filled in the numbers.
#
# [Position in the workflow]
#   Single-CpG linear model results (from Lily/Saurav) → [01 this script] → paper Table 3
#
# [Input]
#   $1  directory: linear_model_result_for_mu<mu>_repetition_<k>.csv (columns chrom,start,end,PVALS)
#   $2  output directory (default Comb-P-Folders)
#
# [Output]  <OUT>/<scenario>/ (comb-p results, run_time.txt), combp_runtime_summary.tsv
#
# [Steps]
#   Step 1  each CSV: convert to sorted BED → run comb-p → record milliseconds
#   Step 2  mean and SD (seconds) by effect size mu
#
# [Scenarios in the paper]  mu = 0, 0.025, 0.05, 0.10, 0.15, 0.20, 0.30, 0.40
#   Real data: 62 samples (31 tumor / 31 normal), 333,757 probes
#
# [Usage]  bash 01_combp_runtime.sh csv_dir Comb-P-Folders
#
# [Source] compiled from prepare_for_comb-P.R + run_comb-p_with_time_for_each_miu.sh + ZG_combp_time.R
# =============================================================================


set -euo pipefail
IN=${1:?dir with *.csv}
OUT=${2:-Comb-P-Folders}
mkdir -p "$OUT"


# Step 1 · Run and time each file ----------------------------------------------

for csv in "$IN"/*.csv; do
  n=$(basename "$csv" .csv)
  mkdir -p "$OUT/$n"
  # CSV → tab-separated file sorted by chromosome and position
  { echo -e "chrom\tstart\tend\tPVALS"; tail -n +2 "$csv" | tr -d '"' | tr ',' '\t' | sort -k1,1 -k2,2n; } > "$OUT/$n/$n.bed"
  (
    cd "$OUT/$n"
    t0=$(date +%s%N)
    # --seed 1e-1: p threshold to start a region; --dist 500: merge within 500 bp
    comb-p pipeline -c 4 --seed 1e-1 --dist 500 -p Train --region-filter-p 0.1 --annotate hg19 "$n.bed" > comb-p.log 2>&1
    echo $(( ($(date +%s%N) - t0) / 1000000 )) > run_time.txt      # Milliseconds
  )
done


# Step 2 · Summarize by mu -----------------------------------------------------
# Take mu from the directory name; awk accumulates, then mean and sample SD

for d in "$OUT"/*; do
  mu=$(basename "$d" | sed -E 's/.*_mu([0-9.]+)_repetition.*/\1/')
  echo -e "$mu\t$(cat "$d/run_time.txt")"
done |
  awk -F'\t' '{s[$1]+=$2/1000; ss[$1]+=($2/1000)^2; n[$1]++} END{print "mu\tn\tmean_s\tsd_s"; for(m in s){mean=s[m]/n[m]; sd=(n[m]>1)?sqrt((ss[m]-n[m]*mean^2)/(n[m]-1)):0; printf "%s\t%d\t%.2f\t%.2f\n", m, n[m], mean, sd}}' |
  sort -g | tee combp_runtime_summary.tsv
