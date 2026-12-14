#!/usr/bin/env bash
# =============================================================================
# 02_ChIPseq / 01  --  ChIP-seq upstream (version for the Briegel lab LBH project)
# =============================================================================
#
# [Goal]  FASTQ → BAM → peaks + bigWig tracks
#
# [Position in the workflow]
#   FASTQ → [01 this script] → BAM, peaks → 02_diffbind_annotate_overlap.R
#   (for the other upstream see 01b: core facility parameters used for the Leclerc project)
#
# [Input]
#   $1 samples.tsv   sample <TAB> fastq(.gz) <TAB> input control sample (or NA) <TAB> mark type (narrow|broad)
#   $2 BWA index prefix
#   $3 output directory (default chip)
#   Environment variables: THREADS(16)  GSIZE(hs)
#
# [Output]  qc/  bam/  peaks/  bw/ under <OUT>/
#
# [Steps]
#   Step 1  FastQC + MultiQC
#   Step 2  per sample: BWA alignment → duplicate removal → bigWig
#   Step 3  per sample peak calling:
#             narrow (H3K27Ac, transcription factor LBH)  MACS2
#             broad  (H3K27me3)                           SICER
#
# [Notes]
#   Tools and versions copied from the Methods sent to the Briegel lab (2020-06 to 10, email 17e2e1a07b372d98):
#   FastQC 0.11.4, MultiQC 1.7, BWA 0.7.17 (hg38), samtools 1.3, MACS2 2.1.1,
#   SICER 0.1.1. The email gives no parameters; usual values of each tool are used below (reconstructed).
#
# [Caution]  Run step 3 only after step 2 is complete for all samples, since control BAMs are needed.
#
# [Usage]  bash 01_chipseq_align_peaks.sh samples.tsv bwa_index_prefix chip
# =============================================================================


set -euo pipefail
SAMPLES=${1:?samples.tsv}
BWA_IDX=${2:?bwa index prefix}
OUT=${3:-chip}
T=${THREADS:-16}
GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{qc,bam,peaks,bw}


# Step 1 · Raw read QC ---------------------------------------------------------

cut -f2 "$SAMPLES" | grep -v '^#' | xargs fastqc -t 4 -o "$OUT/qc"
multiqc -o "$OUT/qc" "$OUT/qc"


# Step 2 · Alignment, duplicate removal, tracks --------------------------------

while IFS=$'\t' read -r s fq ctl mark; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  bwa mem -t "$T" "$BWA_IDX" "$fq" | samtools sort -@ 4 -o "$OUT/bam/$s.sorted.bam" -
  samtools markdup -r -@ 4 "$OUT/bam/$s.sorted.bam" "$OUT/bam/$s.bam"      # -r: remove duplicate reads
  samtools index "$OUT/bam/$s.bam"
  bamCoverage -b "$OUT/bam/$s.bam" -o "$OUT/bw/$s.bw" --normalizeUsing CPM -p "$T"   # For IGV, CPM-normalized
done < "$SAMPLES"


# Step 3 · Peak calling --------------------------------------------------------

while IFS=$'\t' read -r s fq ctl mark; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  # With an input control, build the -c arguments for MACS2 (MC) and SICER (SC)
  MC=""
  SC=""
  if [[ "$ctl" != NA ]]; then
    MC="-c $OUT/bam/$ctl.bam"
    SC="-c $OUT/peaks/$ctl.bed"
  fi

  if [[ "$mark" == narrow ]]; then
    macs2 callpeak -t "$OUT/bam/$s.bam" $MC -f BAM -g "$GSIZE" -n "$s" -q 0.05 --outdir "$OUT/peaks"
  else
    # Broad peaks. Originally SICER 0.1.1 (window 200, gap 600, FDR 0.01); here the sicer command of SICER2
    # SICER only takes BED; convert first
    bedtools bamtobed -i "$OUT/bam/$s.bam" > "$OUT/peaks/$s.bed"
    [[ "$ctl" != NA ]] && bedtools bamtobed -i "$OUT/bam/$ctl.bam" > "$OUT/peaks/$ctl.bed"
    sicer -t "$OUT/peaks/$s.bed" $SC -s hg38 -w 200 -g 600 -fdr 0.01 -o "$OUT/peaks"
  fi
done < "$SAMPLES"

# Public data with several runs per sample (e.g. MCF7 marks of GSE31755) are merged first:
#   samtools merge out.bam run1.bam run2.bam
