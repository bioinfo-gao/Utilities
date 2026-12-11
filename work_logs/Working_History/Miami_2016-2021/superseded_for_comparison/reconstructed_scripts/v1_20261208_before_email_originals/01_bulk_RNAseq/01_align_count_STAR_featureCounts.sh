#!/usr/bin/env bash
# Miami BBSR core bulk RNA-seq upstream (2017-2021): FastQC -> STAR -> featureCounts per sample.
# Evidence: e-mails report STAR/TopHat alignment (95-97% mapped, ~5% duplication) and the DESeq2 template reads
# per-sample featureCounts tables named STAR_<sample>.count (+ .summary). Exact STAR/featureCounts flags were NOT
# preserved; the flags below are standard choices and must be treated as a reconstruction.
# samples.tsv: sample <TAB> R1.fastq.gz <TAB> R2.fastq.gz
set -euo pipefail
SAMPLES=${1:?samples.tsv}; STAR_INDEX=${2:?STAR index}; GTF=${3:?gtf}; OUT=${4:-.}; T=${THREADS:-16}; STRAND=${STRAND:-0}
mkdir -p "$OUT"/{fastqc,bam,Count}
while IFS=$'\t' read -r s r1 r2; do
  [[ -z "$s" || "$s" == \#* ]] && continue
  fastqc -t 4 -o "$OUT/fastqc" "$r1" ${r2:+"$r2"}
  STAR --runThreadN "$T" --genomeDir "$STAR_INDEX" --readFilesIn "$r1" ${r2:+"$r2"} --readFilesCommand zcat \
       --outSAMtype BAM SortedByCoordinate --outFileNamePrefix "$OUT/bam/${s}_"
  samtools index "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
  featureCounts -T "$T" ${r2:+-p} -s "$STRAND" -a "$GTF" -o "$OUT/Count/STAR_${s}.count" "$OUT/bam/${s}_Aligned.sortedByCoord.out.bam"
done < "$SAMPLES"
multiqc -o "$OUT/multiqc" "$OUT"
