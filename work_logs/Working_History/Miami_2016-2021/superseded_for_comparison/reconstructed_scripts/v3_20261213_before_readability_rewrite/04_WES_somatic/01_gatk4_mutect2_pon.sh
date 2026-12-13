#!/usr/bin/env bash
# Somatic WES with GATK 4.1.1 + Mutect2 + Panel of Normals, as documented by ZG in
# original_recovered/05_WES_GATK4_Mutect2_ANNOVAR/Analysis_WES-matched-normal-2020-09-09.md (endometrial-cancer WES 2019,
# tumoroid WES 2020). At BBSR the steps were run through R wrappers (run_bbsr_NGS_pip_convertFASTQ / _wes / _wes_PON2 /
# _wes_MUT_ver1.0_ZG.r -> Cromwell WDL "gatk4 data-processing"); those wrappers are not preserved, so this script calls the
# same GATK tools directly. Lessons recorded in the doc: convert FASTQ->uBAM one sample at a time (disk), split BWA runs into
# groups (JVM out-of-memory), PON per tissue source (tissue vs swab normals), matched normal => do not also use the PON.
# samples.tsv: sample <TAB> R1 <TAB> R2 <TAB> role(tumor|normal) <TAB> matched_normal(or NA) <TAB> pon_group
set -euo pipefail
S=${1:?samples.tsv}; REF=${2:?Homo_sapiens_assembly38.fasta}; IV=${3:?exome intervals}; GNOMAD=${4:?af-only-gnomad.hg38.vcf.gz}
DBSNP=${DBSNP:?dbsnp vcf}; KNOWN_INDELS=${KNOWN_INDELS:?Mills_and_1000G vcf}; OUT=${OUT:-wes}; T=${THREADS:-8}
mkdir -p "$OUT"/{ubam,bam,pon,vcf}
while IFS=$'\t' read -r s r1 r2 role mn pg; do [[ -z "$s" || "$s" == \#* ]] && continue
  gatk FastqToSam -F1 "$r1" -F2 "$r2" -O "$OUT/ubam/$s.u.bam" -SM "$s" -RG "$s" -PL ILLUMINA
  gatk SamToFastq -I "$OUT/ubam/$s.u.bam" -F /dev/stdout --INTERLEAVE true \
   | bwa mem -K 100000000 -p -t "$T" -Y "$REF" /dev/stdin \
   | gatk MergeBamAlignment -ALIGNED /dev/stdin -UNMAPPED "$OUT/ubam/$s.u.bam" -R "$REF" -O "$OUT/bam/$s.merged.bam" \
       --SORT_ORDER unsorted --ATTRIBUTES_TO_RETAIN X0 --CLIP_ADAPTERS false --MAX_INSERTIONS_OR_DELETIONS -1
  gatk MarkDuplicates -I "$OUT/bam/$s.merged.bam" -O "$OUT/bam/$s.md.bam" -M "$OUT/bam/$s.md.txt" --ASSUME_SORT_ORDER queryname
  gatk SortSam -I "$OUT/bam/$s.md.bam" -O "$OUT/bam/$s.sorted.bam" -SO coordinate --CREATE_INDEX true
  gatk BaseRecalibrator -I "$OUT/bam/$s.sorted.bam" -R "$REF" -L "$IV" --known-sites "$DBSNP" --known-sites "$KNOWN_INDELS" -O "$OUT/bam/$s.recal.table"
  gatk ApplyBQSR -I "$OUT/bam/$s.sorted.bam" -R "$REF" -bqsr "$OUT/bam/$s.recal.table" -O "$OUT/bam/$s.bam"
done < "$S"
# ---- Panel of normals, one per normal source (pon_group), e.g. "tissue" and "swab"
for pg in $(awk -F'\t' '$4=="normal"{print $6}' "$S" | sort -u); do
  args=()
  for s in $(awk -F'\t' -v g="$pg" '$4=="normal" && $6==g {print $1}' "$S"); do
    gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" -L "$IV" --max-mnp-distance 0 -O "$OUT/pon/$s.vcf.gz"; args+=(-V "$OUT/pon/$s.vcf.gz"); done
  gatk GenomicsDBImport -R "$REF" -L "$IV" --genomicsdb-workspace-path "$OUT/pon/db_$pg" "${args[@]}"
  gatk CreateSomaticPanelOfNormals -R "$REF" --germline-resource "$GNOMAD" -V "gendb://$OUT/pon/db_$pg" -O "$OUT/pon/pon_$pg.vcf.gz"
done
# ---- tumours: matched normal if available, else tumour-only + PON of the same source
while IFS=$'\t' read -r s r1 r2 role mn pg; do [[ "$role" != tumor ]] && continue
  if [[ "$mn" != NA ]]; then extra=(-I "$OUT/bam/$mn.bam" -normal "$mn"); else extra=(--panel-of-normals "$OUT/pon/pon_$pg.vcf.gz"); fi
  gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" "${extra[@]}" --germline-resource "$GNOMAD" -L "$IV" -O "$OUT/vcf/$s.unfiltered.vcf.gz"
  gatk FilterMutectCalls -R "$REF" -V "$OUT/vcf/$s.unfiltered.vcf.gz" -O "$OUT/vcf/${s}_filtered.vcf.gz"
done < "$S"
# Tumoroid 2020 follow-up (Ban): document FilterMutectCalls parameters and keep NLOD/TLOD columns in the annotation table.
