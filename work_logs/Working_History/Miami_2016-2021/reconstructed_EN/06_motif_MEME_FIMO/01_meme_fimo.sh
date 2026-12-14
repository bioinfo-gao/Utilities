#!/usr/bin/env bash
# =============================================================================
# 06_motif_MEME_FIMO / 01  --  de novo motif discovery, then sequence scanning to count motif-containing fraction
# =============================================================================
#
# [Goal]
#   Compare the fraction carrying discovered motifs among sequences of up / unchanged / down gene sets.
#   Used for David Ho lab project #130 (5'UTR of eIF5B pSILAC, SMC1 peak summits)
#   and Miyoung Shin's EZH2 genes (2017-2018).
#
# [Position in the workflow]
#   Sequence extraction (summit ±50 bp or 5'UTR; Motif_analysis_ZG1.Rmd / feature_id3.R)
#   → seq.{up,no_change,down}.fa → [01 this script]
#
# [Input]  seq.up.fa, seq.no_change.fa, seq.down.fa in the current directory
#           Environment variable HOCOMOCO = HOCOMOCOv10_HUMAN_mono_meme_format.meme
# [Output]  meme_<group>/, memechip_<group>/, fimo_<group>/, motif_fraction.tsv
#
# [Steps]  for each group:
#   Step 1  remove sequences <= 20 nt
#   Step 2  MEME de novo discovery (zoops: 0 or 1 occurrence per sequence; no database)
#   Step 3  MEME-ChIP comparison with the HOCOMOCO database
#   Step 4  FIMO scan with the discovered motifs
#   Step 5  fraction of sequences containing a motif
#
# [Results then]  up 1344/3024 = 44.4 %, no change 101/4141 = 2.4 %, down 137/1739 = 7.9 %
#
# [Usage]  HOCOMOCO=/path/HOCOMOCO.meme bash 01_meme_fimo.sh
#
# [Source] original_recovered/02_Motif_MEME_FIMO/David_Ho/Note_for_procedure
# =============================================================================


set -euo pipefail
DB=${HOCOMOCO:?HOCOMOCOv10_HUMAN_mono_meme_format.meme}

for set in up no_change down; do
  fa=seq.$set.fa                                  # FASTA of this group

  # Step 1: sequences too short cannot hold a motif
  seqkit seq -m 21 "$fa" > seq.$set.min21.fa

  # Step 2: at most 3 motifs, minimum width 8
  meme seq.$set.min21.fa -dna -oc meme_$set -mod zoops -minw 8 -maxsize 600000 -nmotifs 3

  # Step 3: compare with known transcription factor motifs
  meme-chip -oc memechip_$set -db "$DB" seq.$set.min21.fa -spamo-skip -fimo-skip

  # Step 4: scan. Use meme.txt directly (replaces the manual "minimal MEME" export done then)
  fimo --oc fimo_$set meme_$set/meme.txt seq.$set.min21.fa

  # Step 5: denominator = total sequences, numerator = sequences with at least one hit
  n_tot=$(grep -c '>' seq.$set.min21.fa)
  n_hit=$(awk -F'\t' 'NR>1 && $0!~/^#/ && NF>3 {print $3}' fimo_$set/fimo.tsv | sort -u | wc -l)
  awk -v s=$set -v h=$n_hit -v t=$n_tot 'BEGIN{printf "%s\t%d/%d\t%.1f%%\n", s, h, t, 100*h/t}'
done | tee motif_fraction.tsv                     # Collect the three groups into one table
