#!/usr/bin/env bash
# =============================================================================
# 01_bulk_RNAseq / 01  --  bulk RNA-seq upstream: FASTQ → per-sample gene counts
# =============================================================================
#
# [Goal]  Standard upstream workflow of the Miami BBSR core facility (2017-2021)
#
# [Position in the workflow]
#   FASTQ → [01 this script] → Count/STAR_<sample>.count → 02_deseq2_two_group.R
#
# [Input]
#   $1 samples.tsv   sample <TAB> R1.fastq.gz <TAB> R2.fastq.gz (leave R2 empty for single-end)
#   $2 STAR index directory
#   $3 GTF
#   $4 output directory (default: current directory)
#   Environment variables: THREADS(16)  STRAND(0)  ADAPTERS  TRIM_STEPS
#
# [Output]  fastqc/  trim/  bam/  Count/  multiqc/ under <OUT>/
#
# [Steps]  For each sample:
#   Step 1  FastQC          raw read QC
#   Step 2  Trimmomatic     adapter removal and low-quality end trimming (PE and SE branches)
#   Step 3  STAR            alignment; coordinate-sorted, indexed BAM
#   Step 4  featureCounts   counting by gene_id
#   After all samples are done:
#   Step 5  MultiQC         aggregated QC report
#
# [What is backed by original records]
#   Versions are copied from the Methods ZG wrote for clients: Trimmomatic 0.32, STAR 2.5.0,
#   featureCounts 1.5.0, MultiQC 1.7 (Dunfa 2021-04 / Juan 2021-08; Moro et al. 2020).
#   Not preserved: the Trimmomatic parameter string and STAR parameters -- used below are
#   the PE example from the Trimmomatic manual and STAR defaults (reconstructed).
#   Evidence: original_recovered/10_email_forwards_2022-01/c_*.
#
# [Usage]  bash 01_align_count_STAR_featureCounts.sh samples.tsv STAR_index genes.gtf out
# =============================================================================


# Step 0 · Parameters ----------------------------------------------------------

set -euo pipefail
SAMPLES=${1:?samples.tsv}
STAR_INDEX=${2:?STAR index}
GTF=${3:?gtf}
OUT=${4:-.}
T=${THREADS:-16}
STRAND=${STRAND:-0}                  # featureCounts -s: 0 unstranded, 1 forward, 2 reverse
ADAPTERS=${ADAPTERS:-TruSeq3-PE.fa}
# Adapter clipping; cut leading/trailing quality < 3; cut where 4 bp window mean < 15; drop < 36 bp
TRIM_STEPS=${TRIM_STEPS:-"ILLUMINACLIP:${ADAPTERS}:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36"}
mkdir -p "$OUT"/{fastqc,trim,bam,Count}


# Steps 1-4 · Per sample -------------------------------------------------------

while IFS=$'\t' read -r s r1 r2; do
  [[ -z "$s" || "$s" == \#* ]] && continue          # Skip blank lines and comment lines

  # Step 1: QC
  fastqc -t 4 -o "$OUT/fastqc" "$r1" ${r2:+"$r2"}

  # Step 2: trimming. IN records the files to align (unpaired reads unused for paired-end)
  if [[ -n "${r2:-}" ]]; then
    trimmomatic PE -threads "$T" "$r1" "$r2" "$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R1.unpaired.fq.gz" \
      "$OUT/trim/${s}_R2.fq.gz" "$OUT/trim/${s}_R2.unpaired.fq.gz" $TRIM_STEPS 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R2.fq.gz")
  else
    # For single-end, switch the adapter file name to the SE version
    trimmomatic SE -threads "$T" "$r1" "$OUT/trim/${s}_R1.fq.gz" ${TRIM_STEPS/TruSeq3-PE/TruSeq3-SE} 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz")
  fi

  # Step 3: alignment
  STAR --runThreadN "$T" --genomeDir "$STAR_INDEX" --readFilesIn "${IN[@]}" --readFilesCommand zcat \
       --outSAMtype BAM SortedByCoordinate --outFileNamePrefix "$OUT/bam/${s}_"
  samtools index "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"

  # Step 4: counting. Add -p for paired-end; STAR_<sample>.count is the name script 02 expects
  featureCounts -T "$T" ${r2:+-p} -s "$STRAND" -g gene_id -a "$GTF" -o "$OUT/Count/STAR_${s}.count" \
       "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
done < "$SAMPLES"


# Step 5 · Aggregate QC --------------------------------------------------------

multiqc -o "$OUT/multiqc" "$OUT"

# Public data (Juan 2021, GSE94919): fastq-dump <SRR> first (SRA-tools 2.4.0), then same steps
