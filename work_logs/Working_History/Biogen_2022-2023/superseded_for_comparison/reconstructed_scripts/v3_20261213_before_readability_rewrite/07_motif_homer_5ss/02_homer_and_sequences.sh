#!/usr/bin/env bash
# HOMER de-novo motif enrichment at the 5' splice sites vs matched background, then top-5 motifs and raw sequences.
# From run.02.homer.qsub, sub.02.collect_top_motifs.bash, ZG_run.04.from_bed_to_sequence.bash (2023).
# Expected positive control for SMN2-type splice modulators: GA|GUAAG-like 5'ss (GAGTAAG) enrichment.
set -euo pipefail
BED_DIR=${1:?bed dir}; GENOME=${2:?hg38 or genome.fa}; FASTA=${3:?genome.fa for bedtools}; THREADS=${THREADS:-8}
BG=$BED_DIR/nearExon_matchedbG_window_10.bed; mkdir -p res.02.homer res.04.sequence
for fin in "$BED_DIR"/*_rmats_SE.bed; do
  base=$(basename "$fin" .bed); od=res.02.homer/homer_$base
  findMotifsGenome.pl "$fin" "$GENOME" "$od" -rna -preparsedDir "$od/preparsed" -S 10 -len 7,8,9,10 -bg "$BG" -p "$THREADS"
  cat "$od"/homerResults/motif{1..5}.motif > "$od/1.${base}_motif_top5_collected.txt" 2>/dev/null || true
  # strand-aware sequences (-s takes the reverse complement on - strand); col1 coordinate, col2 sequence, col3 gene name
  paste <(bedtools getfasta -s -fi "$FASTA" -bed "$fin" -tab) <(bedtools getfasta -s -name -fi "$FASTA" -bed "$fin" -tab | cut -f1) \
    > res.04.sequence/$base.txt
done
