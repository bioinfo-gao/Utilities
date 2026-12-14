#!/usr/bin/env bash
# =============================================================================
# 02_ChIPseq / 01b  --  ChIP-seq upstream (core facility version with per-command parameters; ENCODE style)
# =============================================================================
#
# [Goal]  FASTQ → filtered BAM → peaks → IDR consensus peaks between replicates
#
# [Position in the workflow]
#   FASTQ → [01b this script] → peaks → 03_consensus_peaks_deseq2_homer.R
#
# [Project and credit]
#   Leclerc AMPK project (CN2 cells; HA, INTS11, TAF1, RNAPII, H3K4me3, H3K27ac; 2020-01).
#   The upstream was done by Daniel Karl, not ZG; ZG did all downstream analysis (03).
#
# [Input]
#   $1 samples.tsv   sample <TAB> fastq.gz <TAB> control sample (or NA) <TAB> replicate group (or NA)
#                    Samples with the same group name go into IDR
#   $2 BWA index of GRCh38_no_alt
#   $3 blacklist.bed.gz
#   $4 output directory (default chip)
#   Environment variables: THREADS(16)  GSIZE(hs)
#
# [Output]  trim/  bam/  peaks/  idr/  qc/ under <OUT>/
#
# [Steps]
#   Step 1  per sample: cutadapt → (fastq-screen) → bwa aln → filter → mark and remove duplicates → strand correlation QC
#   Step 2  per sample: MACS2 (relaxed threshold) → remove blacklist → keep top 300,000
#   Step 3  per replicate group: IDR < 0.05
#   (IDR = Irreproducible Discovery Rate between replicates)
#
# [Basis]  Report "Guy-ChipSeq-2021-12-28-1.docx" section 4.1 "Command used by Daniel",
#   parameters copied: cutadapt 1.15, bwa 0.7.17, fastq-screen 0.11.3, samtools 1.3,
#   picard, phantompeakqualtools 1.2, macs2 2.1.1.20160309, blacklist ENCSR636HFF, IDR 1.2.
#   Reference GRCh38_no_alt_analysis_set_GCA_000001405.15. QC statement in the report:
#   usable reads > 20 M, mapping rate > 96%. Loops, file names and the IDR call form are reconstructed.
#
# [Usage]  bash 01b_chipseq_upstream_core_flags.sh chip.tsv GRCh38_noalt_bwa hg38_blacklist.bed.gz chip
# =============================================================================


set -euo pipefail
SAMPLES=${1:?samples.tsv}
BWA_IDX=${2:?bwa index of GRCh38_no_alt}
BLACKLIST=${3:?blacklist.bed.gz}
OUT=${4:-chip}
T=${THREADS:-16}
GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{trim,bam,peaks,idr,qc}


# Step 1 · Alignment and filtering ---------------------------------------------

while IFS=$'\t' read -r s fq ctl grp; do
  [[ -z "$s" || "$s" == \#* ]] && continue

  # Trim adapters and NextSeq polyG tails; drop reads < 18 bp
  cutadapt --nextseq-trim=20 -m 18 -a AGATCGGAAGAGC -o "$OUT/trim/$s.fq.gz" "$fq" > "$OUT/qc/$s.cutadapt.log"

  # Contamination screen (only if installed)
  command -v fastq_screen >/dev/null && fastq_screen --aligner bowtie2 --subset 100000 --outdir "$OUT/qc" "$OUT/trim/$s.fq.gz" || true

  # bwa aln: seed 32, 3' quality trimming 5
  bwa aln -l 32 -q 5 -k 2 -t "$T" "$BWA_IDX" "$OUT/trim/$s.fq.gz" > "$OUT/bam/$s.sai"
  # -F 1804: remove unmapped / secondary / QC-fail / duplicate etc.; -q 30: MAPQ filter
  bwa samse "$BWA_IDX" "$OUT/bam/$s.sai" "$OUT/trim/$s.fq.gz" | samtools view -b -F 1804 -q 30 - | samtools sort -@ 4 -o "$OUT/bam/$s.filt.bam" -

  # Mark duplicates first, then filter them out (1804 includes 1024 = duplicate flag)
  picard MarkDuplicates I="$OUT/bam/$s.filt.bam" O="$OUT/bam/$s.dupmark.bam" M="$OUT/qc/$s.dup.txt" VALIDATION_STRINGENCY=LENIENT REMOVE_DUPLICATES=false
  samtools view -b -F 1804 "$OUT/bam/$s.dupmark.bam" > "$OUT/bam/$s.HQ.bam"
  samtools index "$OUT/bam/$s.HQ.bam"

  # Strand cross-correlation QC (NSC / RSC, only if installed)
  command -v run_spp.R >/dev/null && Rscript "$(command -v run_spp.R)" -c="$OUT/bam/$s.HQ.bam" -savp -out="$OUT/qc/$s.spp.qc" || true
done < "$SAMPLES"


# Step 2 · Peak calling --------------------------------------------------------
# Threshold deliberately relaxed (p 0.01) because IDR filters afterwards

while IFS=$'\t' read -r s fq ctl grp; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  C=()                                       # Control argument (when input exists)
  [[ "$ctl" != NA ]] && C=(-c "$OUT/bam/$ctl.HQ.bam")
  [[ "$ctl" == NA && "$grp" == NA ]] && continue      # No peak calling on the input samples themselves

  macs2 callpeak -t "$OUT/bam/$s.HQ.bam" "${C[@]}" -f BAM -g "$GSIZE" -n "$s" -p 0.01 --nomodel --shift 0 --outdir "$OUT/peaks"
  # Remove blacklist regions; sort by column 8 (-log10 p) and keep the top 300000
  bedtools intersect -v -a "$OUT/peaks/${s}_peaks.narrowPeak" -b "$BLACKLIST" | sort -k8,8gr | head -n 300000 > "$OUT/peaks/$s.filt.narrowPeak"
done < "$SAMPLES"


# Step 3 · IDR between replicates ----------------------------------------------
# The overlap analysis of TAF1, HA, RNAP2, INTS11 in the report used IDR < 0.05

for grp in $(awk -F'\t' '!/^#/ && $4!="NA"{print $4}' "$SAMPLES" | sort -u); do
  mapfile -t reps < <(awk -F'\t' -v g="$grp" '$4==g{print $1}' "$SAMPLES")
  [[ ${#reps[@]} -lt 2 ]] && { echo "$grp: single replicate -> no IDR, use filtered MACS2 peaks"; continue; }
  # Only the first two replicates are used
  idr --samples "$OUT/peaks/${reps[0]}.filt.narrowPeak" "$OUT/peaks/${reps[1]}.filt.narrowPeak" --input-file-type narrowPeak \
      --rank p.value --soft-idr-threshold 0.05 --output-file "$OUT/idr/$grp.idr.narrowPeak" --plot
  # Column 12 = -log10(global IDR)
  awk '$12 >= -log(0.05)/log(10)' "$OUT/idr/$grp.idr.narrowPeak" > "$OUT/idr/$grp.IDR0.05.narrowPeak"
done
