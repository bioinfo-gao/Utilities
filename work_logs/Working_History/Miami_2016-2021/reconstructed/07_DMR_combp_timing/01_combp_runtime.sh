#!/usr/bin/env bash
# =============================================================================
# 07_DMR_combp_timing / 01  --  comb-p 找差异甲基化区域 (DMR) 的运行时间测试
# =============================================================================
#
# 【目标】
#   DMR 方法比较论文（Mallik et al., Brief Bioinform 2019）表 3 的运行时间列；
#   ZG 负责跑 comb-p 并填数。
#
# 【在流程中的位置】
#   单 CpG 线性模型结果（Lily/Saurav 提供） → 【01 本脚本】 → 论文表 3
#
# 【输入】
#   $1  目录：linear_model_result_for_mu<mu>_repetition_<k>.csv（列 chrom,start,end,PVALS）
#   $2  输出目录（默认 Comb-P-Folders）
#
# 【输出】  <OUT>/<场景>/（comb-p 结果、run_time.txt），combp_runtime_summary.tsv
#
# 【步骤】
#   步骤 1  每个 CSV：转成排序的 BED → 跑 comb-p → 记毫秒数
#   步骤 2  按效应量 mu 汇总均值与标准差（秒）
#
# 【论文里的场景】  mu = 0, 0.025, 0.05, 0.10, 0.15, 0.20, 0.30, 0.40
#   真实数据：62 样本（31 肿瘤 / 31 正常），333,757 探针
#
# 【用法】  bash 01_combp_runtime.sh csv_dir Comb-P-Folders
#
# 【来源】 整理自 prepare_for_comb-P.R + run_comb-p_with_time_for_each_miu.sh + ZG_combp_time.R
# =============================================================================


set -euo pipefail
IN=${1:?dir with *.csv}
OUT=${2:-Comb-P-Folders}
mkdir -p "$OUT"


# 步骤 1 · 逐文件运行并计时 ---------------------------------------------------

for csv in "$IN"/*.csv; do
  n=$(basename "$csv" .csv)
  mkdir -p "$OUT/$n"
  # CSV → 按染色体、位置排序的制表符文件
  { echo -e "chrom\tstart\tend\tPVALS"; tail -n +2 "$csv" | tr -d '"' | tr ',' '\t' | sort -k1,1 -k2,2n; } > "$OUT/$n/$n.bed"
  (
    cd "$OUT/$n"
    t0=$(date +%s%N)
    # --seed 1e-1: 起始区域 p 阈值；--dist 500: 500 bp 内合并
    comb-p pipeline -c 4 --seed 1e-1 --dist 500 -p Train --region-filter-p 0.1 --annotate hg19 "$n.bed" > comb-p.log 2>&1
    echo $(( ($(date +%s%N) - t0) / 1000000 )) > run_time.txt      # 毫秒
  )
done


# 步骤 2 · 按 mu 汇总 ---------------------------------------------------------
# 从目录名取出 mu，awk 累加后算均值和样本标准差

for d in "$OUT"/*; do
  mu=$(basename "$d" | sed -E 's/.*_mu([0-9.]+)_repetition.*/\1/')
  echo -e "$mu\t$(cat "$d/run_time.txt")"
done |
  awk -F'\t' '{s[$1]+=$2/1000; ss[$1]+=($2/1000)^2; n[$1]++} END{print "mu\tn\tmean_s\tsd_s"; for(m in s){mean=s[m]/n[m]; sd=(n[m]>1)?sqrt((ss[m]-n[m]*mean^2)/(n[m]-1)):0; printf "%s\t%d\t%.2f\t%.2f\n", m, n[m], mean, sd}}' |
  sort -g | tee combp_runtime_summary.tsv
