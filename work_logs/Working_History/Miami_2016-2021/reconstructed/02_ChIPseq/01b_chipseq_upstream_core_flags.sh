#!/usr/bin/env bash
# ChIP-seq upstream as run by the Miami core for the Leclerc AMPK project (CN2 cells; HA, INTS11, TAF1, RNAPII, H3K4me3,
# H3K27ac; 2020-01). Upstream was done by Daniel Karl, not ZG; ZG did everything downstream (03_*.R).
# Evidence: report "Guy-ChipSeq-2021-12-28-1.docx" section 4.1 "Command used by Daniel" (flags copied verbatim):
#   cutadapt 1.15: --nextseq-trim=20 -m 18 -a AGATCGGAAGAGC          bwa 0.7.17: -l 32 -q 5 -k 2   (= bwa aln seed options)
#   fastq-screen 0.11.3 (bowtie2, subset 1e5)                         samtools 1.3: -F 1804 -q 30
#   picard MarkDuplicates VALIDATION_STRINGENCY=LENIENT                phantompeakqualtools 1.2
#   macs2 2.1.1.20160309: -p 0.01 --nomodel --shift 0                 ENCODE blacklist ENCSR636HFF; IDR 1.2, IDR < 0.05
#   Reference GRCh38_no_alt_analysis_set_GCA_000001405.15. QC claims in the report: > 20 M usable reads, > 96% mapped.
# The flag set matches the ENCODE TF ChIP-seq pipeline of that era. Glue code (loops, file names, IDR call form) is reconstructed.
# samples.tsv: sample <TAB> fastq.gz <TAB> control_sample(or NA) <TAB> replicate_group (samples sharing it go into IDR)
set -euo pipefail
SAMPLES=${1:?samples.tsv}; BWA_IDX=${2:?bwa index of GRCh38_no_alt}; BLACKLIST=${3:?blacklist.bed.gz}; OUT=${4:-chip}
T=${THREADS:-16}; GSIZE=${GSIZE:-hs}
mkdir -p "$OUT"/{trim,bam,peaks,idr,qc}
while IFS=$'\t' read -r s fq ctl grp; do [[ -z "$s" || "$s" == \#* ]] && continue
  cutadapt --nextseq-trim=20 -m 18 -a AGATCGGAAGAGC -o "$OUT/trim/$s.fq.gz" "$fq" > "$OUT/qc/$s.cutadapt.log"
  command -v fastq_screen >/dev/null && fastq_screen --aligner bowtie2 --subset 100000 --outdir "$OUT/qc" "$OUT/trim/$s.fq.gz" || true
  bwa aln -l 32 -q 5 -k 2 -t "$T" "$BWA_IDX" "$OUT/trim/$s.fq.gz" > "$OUT/bam/$s.sai"
  bwa samse "$BWA_IDX" "$OUT/bam/$s.sai" "$OUT/trim/$s.fq.gz" | samtools view -b -F 1804 -q 30 - | samtools sort -@ 4 -o "$OUT/bam/$s.filt.bam" -
  picard MarkDuplicates I="$OUT/bam/$s.filt.bam" O="$OUT/bam/$s.dupmark.bam" M="$OUT/qc/$s.dup.txt" VALIDATION_STRINGENCY=LENIENT REMOVE_DUPLICATES=false
  samtools view -b -F 1804 "$OUT/bam/$s.dupmark.bam" > "$OUT/bam/$s.HQ.bam"; samtools index "$OUT/bam/$s.HQ.bam"   # 1804 includes 1024 = drop dups
  command -v run_spp.R >/dev/null && Rscript "$(command -v run_spp.R)" -c="$OUT/bam/$s.HQ.bam" -savp -out="$OUT/qc/$s.spp.qc" || true
done < "$SAMPLES"
while IFS=$'\t' read -r s fq ctl grp; do [[ -z "$s" || "$s" == \#* ]] && continue
  C=(); [[ "$ctl" != NA ]] && C=(-c "$OUT/bam/$ctl.HQ.bam")
  [[ "$ctl" == NA && "$grp" == NA ]] && continue                      # input samples themselves
  macs2 callpeak -t "$OUT/bam/$s.HQ.bam" "${C[@]}" -f BAM -g "$GSIZE" -n "$s" -p 0.01 --nomodel --shift 0 --outdir "$OUT/peaks"
  bedtools intersect -v -a "$OUT/peaks/${s}_peaks.narrowPeak" -b "$BLACKLIST" | sort -k8,8gr | head -n 300000 > "$OUT/peaks/$s.filt.narrowPeak"
done < "$SAMPLES"
# IDR between the replicates of each group (report: IDR < 0.05 used for TAF1, HA, RNAP2, INTS11 overlap analyses)
for grp in $(awk -F'\t' '!/^#/ && $4!="NA"{print $4}' "$SAMPLES" | sort -u); do
  mapfile -t reps < <(awk -F'\t' -v g="$grp" '$4==g{print $1}' "$SAMPLES")
  [[ ${#reps[@]} -lt 2 ]] && { echo "$grp: single replicate -> no IDR, use filtered MACS2 peaks"; continue; }
  idr --samples "$OUT/peaks/${reps[0]}.filt.narrowPeak" "$OUT/peaks/${reps[1]}.filt.narrowPeak" --input-file-type narrowPeak \
      --rank p.value --soft-idr-threshold 0.05 --output-file "$OUT/idr/$grp.idr.narrowPeak" --plot
  awk '$12 >= -log(0.05)/log(10)' "$OUT/idr/$grp.idr.narrowPeak" > "$OUT/idr/$grp.IDR0.05.narrowPeak"   # col12 = -log10(global IDR)
done
