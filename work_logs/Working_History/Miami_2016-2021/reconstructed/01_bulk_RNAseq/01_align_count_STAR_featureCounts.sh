#!/usr/bin/env bash
# Miami BBSR core bulk RNA-seq upstream (2017-2021): FastQC -> Trimmomatic -> STAR -> featureCounts per sample -> MultiQC.
# Evidence (versions verbatim from the Methods ZG wrote in client reports, see original_recovered/10_email_forwards_2022-01/c_*):
#   Dunfa 2021-04 / Juan 2021-08: "FastQC ... Trimmomatic (ver.0.32) to remove adapters, platform-specific sequences, and
#   low-quality leading and trailing bases ... STAR (ver.2.5.0) ... featureCounts ver.1.5.0 ... DESeq2"; MultiQC 1.7.
#   Moro et al. 2020: STAR 2.5.0, GENCODE M13, featureCounts 1.5.0 (mouse). Schatz 2019 code: featureCounts -s 1 -p -g gene_id.
#   The DESeq2 template reads per-sample tables named STAR_<sample>.count.
# NOT preserved: the Trimmomatic step string and STAR flags. Values below are the Trimmomatic manual's PE example and STAR
# defaults (reconstruction). samples.tsv: sample <TAB> R1.fastq.gz <TAB> R2.fastq.gz (R2 empty for single-end)
set -euo pipefail
SAMPLES=${1:?samples.tsv}; STAR_INDEX=${2:?STAR index}; GTF=${3:?gtf}; OUT=${4:-.}; T=${THREADS:-16}; STRAND=${STRAND:-0}
ADAPTERS=${ADAPTERS:-TruSeq3-PE.fa}
TRIM_STEPS=${TRIM_STEPS:-"ILLUMINACLIP:${ADAPTERS}:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36"}
mkdir -p "$OUT"/{fastqc,trim,bam,Count}
while IFS=$'\t' read -r s r1 r2; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  fastqc -t 4 -o "$OUT/fastqc" "$r1" ${r2:+"$r2"}
  if [[ -n "${r2:-}" ]]; then
    trimmomatic PE -threads "$T" "$r1" "$r2" "$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R1.unpaired.fq.gz" \
      "$OUT/trim/${s}_R2.fq.gz" "$OUT/trim/${s}_R2.unpaired.fq.gz" $TRIM_STEPS 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz" "$OUT/trim/${s}_R2.fq.gz")
  else
    trimmomatic SE -threads "$T" "$r1" "$OUT/trim/${s}_R1.fq.gz" ${TRIM_STEPS/TruSeq3-PE/TruSeq3-SE} 2> "$OUT/trim/${s}.trimmomatic.log"
    IN=("$OUT/trim/${s}_R1.fq.gz")
  fi
  STAR --runThreadN "$T" --genomeDir "$STAR_INDEX" --readFilesIn "${IN[@]}" --readFilesCommand zcat \
       --outSAMtype BAM SortedByCoordinate --outFileNamePrefix "$OUT/bam/${s}_"
  samtools index "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
  featureCounts -T "$T" ${r2:+-p} -s "$STRAND" -g gene_id -a "$GTF" -o "$OUT/Count/STAR_${s}.count" \
       "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
done < "$SAMPLES"
multiqc -o "$OUT/multiqc" "$OUT"
# Public data (Juan 2021, GSE94919): reads were first fetched with  fastq-dump <SRR>  (SRA-tools 2.4.0), then the same steps.
