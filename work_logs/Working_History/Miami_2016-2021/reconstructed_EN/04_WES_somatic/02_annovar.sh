#!/usr/bin/env bash
# =============================================================================
# 04_WES_somatic / 02  --  ANNOVAR annotation
# =============================================================================
#
# [Goal]  Add gene, function, population frequency and deleteriousness predictions to filtered variants
#
# [Position in the workflow]
#   *_filtered.vcf.gz from 01 → [02 this script] → *multianno* → 03_mutation_summary.R
#
# [Input]   $1 ANNOVAR directory   $2 humandb directory   $3 directory with *_filtered.vcf(.gz)
# [Output]  D_avinput/  and  annot_output/annotation_<sample>.*.csv under $3
#
# [Steps]  for each VCF: convert to avinput → annotate with table_annovar.pl
#
# [Annotation databases]  (same as section 4 of the 2019 document)
#   refGene    gene and function (gx, with gene cross-references)
#   cytoBand   cytogenetic band (r)
#   exac03, avsnp147, dbnsfp30a    population frequency / rsID / deleteriousness prediction (f)
#
# [Manual check]  confirm column 8 of avinput (depth) > 20
#
# [Database download]  (once only)
#   for db in refGene exac03 avsnp147 dbnsfp30a; do
#     $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar $db $HUMANDB
#   done
#   $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb cytoBand $HUMANDB
#
# [Usage]  bash 02_annovar.sh /path/annovar /path/humandb vcf_dir
# =============================================================================


set -euo pipefail
ANNOVAR=${1:?annovar dir}
HUMANDB=${2:?humandb}
VCF_DIR=${3:?dir with *_filtered.vcf(.gz)}

cd "$VCF_DIR"
mkdir -p D_avinput annot_output

for f in *_filtered.vcf*; do
  bn=${f%%_filtered.vcf*}                     # Sample name
  # Step 1: VCF → ANNOVAR input format (zcat -f handles compressed and uncompressed)
  $ANNOVAR/convert2annovar.pl -format vcf4old <(zcat -f "$f") > D_avinput/$bn.avinput 2>/dev/null
  # Step 2: annotate, output CSV
  $ANNOVAR/table_annovar.pl D_avinput/$bn.avinput "$HUMANDB" -buildver hg38 -out annot_output/annotation_$bn -remove \
     -protocol refGene,cytoBand,exac03,avsnp147,dbnsfp30a -operation gx,r,f,f,f -nastring . -csvout -polish \
     -xref "$ANNOVAR/example/gene_fullxref.txt"
done
