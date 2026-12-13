#!/usr/bin/env bash
# ChIP-seq upstream as written in the Methods sent to the Briegel lab (LBH project, 2020-06..10; e-mail 17e2e1a07b372d98):
#   FastQC 0.11.4 + MultiQC 1.7 -> BWA 0.7.17 to hg38 -> samtools 1.3 (merge multi-run public data) ->
#   narrow marks/TF (H3K27Ac, LBH): MACS2 2.1.1 ;  broad mark (H3K27me3): SICER 0.1.1 ;  bigWig tracks for IGV.
# Exact flags were not preserved in the e-mail; values below are the tools' standard ones (reconstruction).
# samples.tsv: sample <TAB> fastq(.gz) <TAB> input_sample(or NA) <TAB> mark(narrow|broad)
set -euo pipefail
SAMPLES=${1:?samples.tsv}; BWA_IDX=${2:?bwa index prefix}; OUT=${3:-chip}; T=${THREADS:-16}; GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{qc,bam,peaks,bw}
cut -f2 "$SAMPLES" | grep -v '^#' | xargs fastqc -t 4 -o "$OUT/qc"; multiqc -o "$OUT/qc" "$OUT/qc"
while IFS=$'\t' read -r s fq ctl mark; do [[ -z "$s" || "$s" == \#* ]] && continue
  bwa mem -t "$T" "$BWA_IDX" "$fq" | samtools sort -@ 4 -o "$OUT/bam/$s.sorted.bam" -
  samtools markdup -r -@ 4 "$OUT/bam/$s.sorted.bam" "$OUT/bam/$s.bam"; samtools index "$OUT/bam/$s.bam"
  bamCoverage -b "$OUT/bam/$s.bam" -o "$OUT/bw/$s.bw" --normalizeUsing CPM -p "$T"
done < "$SAMPLES"
while IFS=$'\t' read -r s fq ctl mark; do [[ -z "$s" || "$s" == \#* ]] && continue
  MC=""; SC=""; if [[ "$ctl" != NA ]]; then MC="-c $OUT/bam/$ctl.bam"; SC="-c $OUT/peaks/$ctl.bed"; fi
  if [[ "$mark" == narrow ]]; then
    macs2 callpeak -t "$OUT/bam/$s.bam" $MC -f BAM -g "$GSIZE" -n "$s" -q 0.05 --outdir "$OUT/peaks"
  else   # SICER (classic 0.1.1 interface: window 200, gap 600, FDR 0.01); here via SICER2 'sicer'
    bedtools bamtobed -i "$OUT/bam/$s.bam" > "$OUT/peaks/$s.bed"
    [[ "$ctl" != NA ]] && bedtools bamtobed -i "$OUT/bam/$ctl.bam" > "$OUT/peaks/$ctl.bed"
    sicer -t "$OUT/peaks/$s.bed" $SC -s hg38 -w 200 -g 600 -fdr 0.01 -o "$OUT/peaks"
  fi
done < "$SAMPLES"
# Public data with several runs per sample (e.g. GSE31755 MCF7 marks) were merged first:  samtools merge out.bam run1.bam run2.bam
