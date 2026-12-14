#!/usr/bin/env bash
# =============================================================================
# 03_ATACseq / 01  --  ATAC-seq upstream (wrapper calling the ENCODE pipeline)
# =============================================================================
#
# [Goal]  Mouse Treg ATAC-seq (Moro/Malek lab; IL-2 / FP / PBS, 0.75 h and 16 h;
#           later also IL-33 and SLE samples), run on the Pegasus cluster
#
# [Position in the workflow]
#   FASTQ → [01 this script] → BAM, peaks → 02 differential counts / 03 peak-set reduction
#
# [Input]  $1 FASTQ directory (<sample>_R1 / _R2)   $2 output directory
#           Environment variables SPECIES(mm10)  THREADS(8)
# [Output]  <OUT>/<sample>/
#
# [What the pipeline does internally]  (this script only calls atac.bds per sample)
#   cutadapt → bowtie2 → filtering (MAPQ, dedup, remove chrM) → Tn5 shift (+4/-5)
#   → MACS2 → IDR / pseudo-replicate overlap → blacklist removal
#
# [Credit]  The upstream is ENCODE/Kundaje atac_dnase_pipelines (BigDataScript), wrapped in the
#   AtacSeq R package started by Aimin Yan; ZG ran and extended it from 2018-04 to 2021-12
#   (from my own recollection, no git history). The call follows the package README.
#
# [Usage]  bash 01_atac_upstream.sh fastq_dir out
#           To redo it today: nf-core/atacseq --genome GRCm38 --input samplesheet.csv
# =============================================================================


set -euo pipefail
FQ_DIR=${1:?fastq dir with <sample>_R1/_R2}
OUT=${2:?out}
SPECIES=${SPECIES:-mm10}

# One sample per R1 file
for r1 in "$FQ_DIR"/*_R1*.fastq.gz; do
  s=$(basename "$r1" | sed 's/_R1.*//')      # Sample name = part of the file name before _R1
  r2=${r1/_R1/_R2}                           # Matching R2
  bds atac.bds -species "$SPECIES" -nth "${THREADS:-8}" -title "$s" -out_dir "$OUT/$s" -fastq1_1 "$r1" -fastq1_2 "$r2" -auto_detect_adapter
done
