#!/usr/bin/env bash
# Usage: 16_rnasequest_bulk_rnaseq.sh init <dnanexus_output_dir>
#        16_rnasequest_bulk_rnaseq.sh qc|run|publish <EA_dir/config.yml>
# 步骤顺序: init(建项目) -> qc(查协变量) -> 手工填 compareInfo.csv -> run(DESeq2) -> publish(QuickOmics)
# 上游(网页操作, 无法脚本化): FASTR -> 选全部样本 -> Human.GRCh38.v34.l1_5.ERCC -> 运行约 18 h
# compareInfo.csv 模板: 00_config/compareInfo.csv
#
# =============================================================================
# 16_rnasequest_bulk_rnaseq.sh  --  bulk RNA-seq：DNAnexus 定量结果 → DESeq2 → QuickOmics
# =============================================================================
# （以上第 2-7 行是本脚本参数不对时打印的用法说明，改动时保持在原行号）
#
# 【目标】  记录用公司流程跑差异表达的调用顺序
#
# 【归属】  RNASequest 是公司流程（github.com/interactivereport/RNASequest），
#           本脚本只是运行顺序，不是该流程的实现。
#
# 【在流程中的位置】
#   DNAnexus RSEM 输出 → 【16 本脚本】 → QuickOmics 对象 → 17_deg_summary.R
#
# 【各步输入输出】
#   init     输入 DNAnexus 输出目录；生成 EA<日期>_N/（config.yml 和空的 data/compareInfo.csv）
#   qc       PCA 与"协变量 vs 分组"检查；需要时在 config.yml 设 covariates_adjust
#   run      按 data/compareInfo.csv 做差异分析
#   publish  发布到 ShinyOne / QuickOmics 给项目组查看
# =============================================================================


set -euo pipefail
[ $# -eq 2 ] || { sed -n '2,7p' "$0"; exit 1; }      # 参数不足时打印第 2-7 行

case $1 in
  init)
    EAinit "$2" ;;
  qc)
    EAqc "$2" ;;
  run)
    # 先填 data/compareInfo.csv。
    # Group_test / Group_ctrl 必须与样本表的 Treatment 值一致，只能用字母、数字、"_"、"."
    csv="$(dirname "$2")/data/compareInfo.csv"
    # 防呆：文件里没有任何 DESeq2 / limma 比较行就停，避免空跑
    [ "$(wc -l < "$csv")" -ge 1 ] && grep -q ',DESeq2,\|,limma' "$csv" || { echo "no comparison rows in $csv" >&2; exit 1; }
    EArun "$2" ;;
  publish)
    EApub "$2" ;;
  *)
    echo "unknown step: $1" >&2
    exit 1 ;;
esac
