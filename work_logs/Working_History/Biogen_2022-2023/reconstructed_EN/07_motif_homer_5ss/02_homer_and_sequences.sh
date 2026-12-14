#!/usr/bin/env bash
# =============================================================================
# 07_motif_homer_5ss / step 2  --  HOMER de novo motif enrichment + site sequence extraction
# =============================================================================
#
# [Goal]
#   Question: do the 5' splice sites of compound-affected exons share a sequence pattern?
#   Positive control expectation: SMN2-type splicing modulators should enrich GA|GUAAG-like sites (GAGTAAG).
#
# [Position in the workflow]
#   BED from 01_make_bed_from_rmats_SE.py → [this script]
#
# [Input]
#   $1  BED directory (output directory of step 1)
#   $2  HOMER genome (hg38 or genome.fa)
#   $3  genome.fa (for bedtools sequence extraction)
#   Environment variable THREADS, default 8
#
# [Output] written to the current directory
#   res.02.homer/homer_<comparison>/   HOMER results and summary of the top 5 motifs
#   res.04.sequence/<comparison>.txt   three columns: coordinate, sequence, gene
#
# [Steps] for each foreground BED:
#   Step 1  findMotifsGenome.pl (background = random exons)
#   Step 2  collect the top 5 motifs
#   Step 3  export the raw sequence of each site
#
# [Source] run.02.homer.qsub, sub.02.collect_top_motifs.bash,
#          ZG_run.04.from_bed_to_sequence.bash (2023)
# =============================================================================


set -euo pipefail
BED_DIR=${1:?bed dir}
GENOME=${2:?hg38 or genome.fa}
FASTA=${3:?genome.fa for bedtools}
THREADS=${THREADS:-8}

BG=$BED_DIR/nearExon_matchedbG_window_10.bed
mkdir -p res.02.homer res.04.sequence

for fin in "$BED_DIR"/*_rmats_SE.bed; do
  base=$(basename "$fin" .bed)
  od=res.02.homer/homer_$base

  # Step 1: motif enrichment. -rna analyzes the RNA strand; -len 7-10 nt; -S 10 reports 10
  findMotifsGenome.pl "$fin" "$GENOME" "$od" -rna -preparsedDir "$od/preparsed" -S 10 -len 7,8,9,10 -bg "$BG" -p "$THREADS"

  # Step 2: concatenate the top 5 motifs (ignore errors if fewer than 5)
  cat "$od"/homerResults/motif{1..5}.motif > "$od/1.${base}_motif_top5_collected.txt" 2>/dev/null || true

  # Step 3: extract sequences by strand (-s: reverse complement on the minus strand).
  # Two getfasta runs give "coordinate+sequence" and "gene name", then pasted side by side
  paste <(bedtools getfasta -s -fi "$FASTA" -bed "$fin" -tab) <(bedtools getfasta -s -name -fi "$FASTA" -bed "$fin" -tab | cut -f1) \
    > res.04.sequence/$base.txt
done
