#!/usr/bin/env bash
# =============================================================================
# 04_WES_somatic / 02  --  ANNOVAR 注释
# =============================================================================
#
# 【目标】  给过滤后的变异加基因、功能、人群频率、有害性预测
#
# 【在流程中的位置】
#   01 的 *_filtered.vcf.gz → 【02 本脚本】 → *multianno* → 03_mutation_summary.R
#
# 【输入】  $1 ANNOVAR 目录   $2 humandb 目录   $3 含 *_filtered.vcf(.gz) 的目录
# 【输出】  $3 下 D_avinput/  和  annot_output/annotation_<样本>.*.csv
#
# 【步骤】  对每个 VCF：转 avinput → table_annovar.pl 注释
#
# 【注释库】（与 2019 文档第 4 节一致）
#   refGene    基因与功能（gx，带基因交叉引用）
#   cytoBand   染色体条带 (r)
#   exac03, avsnp147, dbnsfp30a    人群频率 / rsID / 有害性预测 (f)
#
# 【人工检查】  avinput 第 8 列（深度）确认 > 20
#
# 【数据库下载】（只需一次）
#   for db in refGene exac03 avsnp147 dbnsfp30a; do
#     $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar $db $HUMANDB
#   done
#   $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb cytoBand $HUMANDB
#
# 【用法】  bash 02_annovar.sh /path/annovar /path/humandb vcf_dir
# =============================================================================


set -euo pipefail
ANNOVAR=${1:?annovar dir}
HUMANDB=${2:?humandb}
VCF_DIR=${3:?dir with *_filtered.vcf(.gz)}

cd "$VCF_DIR"
mkdir -p D_avinput annot_output

for f in *_filtered.vcf*; do
  bn=${f%%_filtered.vcf*}                     # 样本名
  # 步骤 1：VCF → ANNOVAR 输入格式（zcat -f 兼容压缩与未压缩）
  $ANNOVAR/convert2annovar.pl -format vcf4old <(zcat -f "$f") > D_avinput/$bn.avinput 2>/dev/null
  # 步骤 2：注释，输出 CSV
  $ANNOVAR/table_annovar.pl D_avinput/$bn.avinput "$HUMANDB" -buildver hg38 -out annot_output/annotation_$bn -remove \
     -protocol refGene,cytoBand,exac03,avsnp147,dbnsfp30a -operation gx,r,f,f,f -nastring . -csvout -polish \
     -xref "$ANNOVAR/example/gene_fullxref.txt"
done
