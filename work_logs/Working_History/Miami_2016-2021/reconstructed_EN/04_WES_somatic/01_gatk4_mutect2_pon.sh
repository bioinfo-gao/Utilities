#!/usr/bin/env bash
# =============================================================================
# 04_WES_somatic / 01  --  somatic mutation calling: GATK4 + Mutect2 + Panel of Normals
# =============================================================================
#
# [Goal]  WES (whole-exome sequencing) FASTQ → filtered somatic mutation VCF
#           (endometrial cancer WES 2019, organoid WES 2020)
#
# [Position in the workflow]
#   FASTQ → [01 this script] → <sample>_filtered.vcf.gz → 02_annovar.sh → 03_mutation_summary.R
#
# [Input]
#   $1 samples.tsv   sample <TAB> R1 <TAB> R2 <TAB> role(tumor|normal) <TAB> matched_normal(or NA) <TAB> pon_group
#   $2 Homo_sapiens_assembly38.fasta
#   $3 exome interval file
#   $4 af-only-gnomad.hg38.vcf.gz
#   Environment variables (required) DBSNP, KNOWN_INDELS (Mills_and_1000G); optional OUT(wes), THREADS(8)
#
# [Output]  ubam/  bam/  pon/  vcf/ under <OUT>/
#
# [Steps]
#   Step 1  per-sample preprocessing: FASTQ → uBAM → align and merge → mark duplicates → sort → BQSR
#   Step 2  one PON per source of normal samples (e.g. one for tissue, one for swab)
#   Step 3  call and filter variants in tumor samples
#   (PON = Panel of Normals, used to remove technical false positives;
#     BQSR = Base Quality Score Recalibration)
#
# [Pairing rule]  matched normal available → use it, without adding the PON
#              no matched normal   → tumor-only mode + PON of the same source
#
# [Experience recorded at the time]
#   FASTQ → uBAM one sample at a time (saves disk); run BWA in batches (avoids JVM out-of-memory);
#   build PONs separately by tissue source.
#
# [Note]  At BBSR, Cromwell WDL was run through R wrapper scripts, which were not preserved;
#   this script calls the same GATK tools directly (GATK 4.1.1).
#
# [Later requirement of the 2020 organoid project] (Ban) record FilterMutectCalls parameters; keep NLOD/TLOD columns in the annotated table
#
# [Source] original_recovered/05_WES_GATK4_Mutect2_ANNOVAR/Analysis_WES-matched-normal-2020-09-09.md
# =============================================================================


set -euo pipefail
S=${1:?samples.tsv}
REF=${2:?Homo_sapiens_assembly38.fasta}
IV=${3:?exome intervals}
GNOMAD=${4:?af-only-gnomad.hg38.vcf.gz}
DBSNP=${DBSNP:?dbsnp vcf}
KNOWN_INDELS=${KNOWN_INDELS:?Mills_and_1000G vcf}
OUT=${OUT:-wes}
T=${THREADS:-8}
mkdir -p "$OUT"/{ubam,bam,pon,vcf}


# Step 1 · Per-sample preprocessing --------------------------------------------

while IFS=$'\t' read -r s r1 r2 role mn pg; do
  [[ -z "$s" || "$s" == \#* ]] && continue

  # 1a. FASTQ → unaligned BAM (with sample name and platform info)
  gatk FastqToSam -F1 "$r1" -F2 "$r2" -O "$OUT/ubam/$s.u.bam" -SM "$s" -RG "$s" -PL ILLUMINA

  # 1b. uBAM → FASTQ → bwa mem → merge with uBAM (piped, no intermediate files)
  gatk SamToFastq -I "$OUT/ubam/$s.u.bam" -F /dev/stdout --INTERLEAVE true \
   | bwa mem -K 100000000 -p -t "$T" -Y "$REF" /dev/stdin \
   | gatk MergeBamAlignment -ALIGNED /dev/stdin -UNMAPPED "$OUT/ubam/$s.u.bam" -R "$REF" -O "$OUT/bam/$s.merged.bam" \
       --SORT_ORDER unsorted --ATTRIBUTES_TO_RETAIN X0 --CLIP_ADAPTERS false --MAX_INSERTIONS_OR_DELETIONS -1

  # 1c. Mark duplicates (queryname order), then coordinate sort
  gatk MarkDuplicates -I "$OUT/bam/$s.merged.bam" -O "$OUT/bam/$s.md.bam" -M "$OUT/bam/$s.md.txt" --ASSUME_SORT_ORDER queryname
  gatk SortSam -I "$OUT/bam/$s.md.bam" -O "$OUT/bam/$s.sorted.bam" -SO coordinate --CREATE_INDEX true

  # 1d. BQSR
  gatk BaseRecalibrator -I "$OUT/bam/$s.sorted.bam" -R "$REF" -L "$IV" --known-sites "$DBSNP" --known-sites "$KNOWN_INDELS" -O "$OUT/bam/$s.recal.table"
  gatk ApplyBQSR -I "$OUT/bam/$s.sorted.bam" -R "$REF" -bqsr "$OUT/bam/$s.recal.table" -O "$OUT/bam/$s.bam"
done < "$S"


# Step 2 · Build PON ----------------------------------------------------------

for pg in $(awk -F'\t' '$4=="normal"{print $6}' "$S" | sort -u); do
  args=()
  # Call each normal sample of this source on its own first
  for s in $(awk -F'\t' -v g="$pg" '$4=="normal" && $6==g {print $1}' "$S"); do
    gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" -L "$IV" --max-mnp-distance 0 -O "$OUT/pon/$s.vcf.gz"
    args+=(-V "$OUT/pon/$s.vcf.gz")
  done
  # Combine into a PON
  gatk GenomicsDBImport -R "$REF" -L "$IV" --genomicsdb-workspace-path "$OUT/pon/db_$pg" "${args[@]}"
  gatk CreateSomaticPanelOfNormals -R "$REF" --germline-resource "$GNOMAD" -V "gendb://$OUT/pon/db_$pg" -O "$OUT/pon/pon_$pg.vcf.gz"
done


# Step 3 · Variant calling in tumor samples -----------------------------------

while IFS=$'\t' read -r s r1 r2 role mn pg; do
  [[ "$role" != tumor ]] && continue
  # Either matched normal or PON
  if [[ "$mn" != NA ]]; then
    extra=(-I "$OUT/bam/$mn.bam" -normal "$mn")
  else
    extra=(--panel-of-normals "$OUT/pon/pon_$pg.vcf.gz")
  fi
  gatk Mutect2 -R "$REF" -I "$OUT/bam/$s.bam" "${extra[@]}" --germline-resource "$GNOMAD" -L "$IV" -O "$OUT/vcf/$s.unfiltered.vcf.gz"
  gatk FilterMutectCalls -R "$REF" -V "$OUT/vcf/$s.unfiltered.vcf.gz" -O "$OUT/vcf/${s}_filtered.vcf.gz"
done < "$S"
