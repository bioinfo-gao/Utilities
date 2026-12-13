#!/usr/bin/env bash
# Mouse Treg ATAC-seq (Moro/Malek lab; IL-2 / FP / PBS time course 0.75 h & 16 h; later IL-33 and SLE samples), Pegasus HPC.
# The upstream was the ENCODE/Kundaje atac_dnase_pipelines (BigDataScript) wrapped by the AtacSeq R package that Aimin Yan
# started (GitLab Zhen-Gao/AtacSeq, README + R/AtacSeq.R, copied under original_recovered/04_*). ZG ran and extended it
# from 2018-04 to 2021-12 (by user's account; no git history). The call below follows that README.
#   Per sample: cutadapt -> bowtie2 -> filter (MAPQ, dedup with picard/sambamba, drop chrM) -> Tn5 shift (+4/-5) ->
#   MACS2 peaks -> IDR / naive overlap between pseudo-replicates -> blacklist filter.
set -euo pipefail
FQ_DIR=${1:?fastq dir with <sample>_R1/_R2}; OUT=${2:?out}; SPECIES=${SPECIES:-mm10}
for r1 in "$FQ_DIR"/*_R1*.fastq.gz; do
  s=$(basename "$r1" | sed 's/_R1.*//'); r2=${r1/_R1/_R2}
  bds atac.bds -species "$SPECIES" -nth "${THREADS:-8}" -title "$s" -out_dir "$OUT/$s" -fastq1_1 "$r1" -fastq1_2 "$r2" -auto_detect_adapter
done
# Modern equivalent (if re-running today): nf-core/atacseq  --genome GRCm38 --input samplesheet.csv
