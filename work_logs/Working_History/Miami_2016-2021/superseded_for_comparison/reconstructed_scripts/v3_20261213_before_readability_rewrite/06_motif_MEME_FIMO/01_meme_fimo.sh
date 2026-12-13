#!/usr/bin/env bash
# De-novo motif discovery and scanning (David Ho lab #130 / eIF5B pSILAC 5'UTRs, SMC1 summits; Miyoung Shin EZH2 genes), 2017-2018.
# Faithful to original_recovered/02_Motif_MEME_FIMO/David_Ho/Note_for_procedure:
#   sequences (Motif_analysis_ZG1.Rmd: +-50 bp around summits, or 5'UTR via feature_id3.R) -> MEME zoops (no database) ->
#   MEME-ChIP vs HOCOMOCO v10 -> FIMO with the discovered motifs -> drop sequences <= 20 nt -> fraction of sequences with a motif.
#   Result then: up 1344/3024 = 44.4 %, no change 101/4141 = 2.4 %, down 137/1739 = 7.9 %.
set -euo pipefail
DB=${HOCOMOCO:?HOCOMOCOv10_HUMAN_mono_meme_format.meme}
for set in up no_change down; do
  fa=seq.$set.fa                                  # FASTA per gene set (up / no_change / down)
  seqkit seq -m 21 "$fa" > seq.$set.min21.fa      # step 6: keep sequences longer than 20 nt
  meme seq.$set.min21.fa -dna -oc meme_$set -mod zoops -minw 8 -maxsize 600000 -nmotifs 3
  meme-chip -oc memechip_$set -db "$DB" seq.$set.min21.fa -spamo-skip -fimo-skip
  fimo --oc fimo_$set meme_$set/meme.txt seq.$set.min21.fa      # meme.txt replaces the manual "minimal MEME" export
  n_tot=$(grep -c '>' seq.$set.min21.fa); n_hit=$(awk -F'\t' 'NR>1 && $0!~/^#/ && NF>3 {print $3}' fimo_$set/fimo.tsv | sort -u | wc -l)
  awk -v s=$set -v h=$n_hit -v t=$n_tot 'BEGIN{printf "%s\t%d/%d\t%.1f%%\n", s, h, t, 100*h/t}'
done | tee motif_fraction.tsv
