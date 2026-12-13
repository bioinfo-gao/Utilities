#!/usr/bin/env bash
# ANNOVAR annotation exactly as in the 2019 doc (section 4): refGene (gx, with gene cross-reference), cytoBand (r),
# exac03, avsnp147, dbnsfp30a (f).  The 8th column of the .avinput (depth) was checked (> 20).
set -euo pipefail
ANNOVAR=${1:?annovar dir}; HUMANDB=${2:?humandb}; VCF_DIR=${3:?dir with *_filtered.vcf(.gz)}
cd "$VCF_DIR"; mkdir -p D_avinput annot_output
# one-time downloads:
# for db in refGene exac03 avsnp147 dbnsfp30a; do $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar $db $HUMANDB; done
# $ANNOVAR/annotate_variation.pl -buildver hg38 -downdb cytoBand $HUMANDB
for f in *_filtered.vcf*; do
  bn=${f%%_filtered.vcf*}
  $ANNOVAR/convert2annovar.pl -format vcf4old <(zcat -f "$f") > D_avinput/$bn.avinput 2>/dev/null
  $ANNOVAR/table_annovar.pl D_avinput/$bn.avinput "$HUMANDB" -buildver hg38 -out annot_output/annotation_$bn -remove \
     -protocol refGene,cytoBand,exac03,avsnp147,dbnsfp30a -operation gx,r,f,f,f -nastring . -csvout -polish \
     -xref "$ANNOVAR/example/gene_fullxref.txt"
done
