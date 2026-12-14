#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 05  --  LOLA: enrichment of differential open regions in public region sets
# =============================================================================
#
# [Goal]
#   Question: binding sites of which known proteins overlap the differential ATAC regions unusually often?
#   LOLA = Locus Overlap Analysis (genomic region overlap enrichment; Moro/Malek project 2021).
#
# [Position in the workflow]
#   Differential peaks from 02 (BED) → [05 this script]
#
# [Input]
#   $1  query_regions.bed     differential peaks
#   $2  universe_peaks.bed    background (all tested peaks)
#   $3  LOLACore/mm10 database directory
#   $4  output directory
#
# [Output]  LOLA_all_results.tsv, LOLA_qValue_lt_0.05.tsv
#
# [Steps]  read regions → load database → runLOLA → write sorted by q
#
# [Reading]  (convention agreed by email)
#   Filter on qValue < 0.05 first, then look at the antibody, cellType and description columns;
#   the filename column gives the GEO source (e.g. GSE41317).
#   Note that LOLA detects "proteins bound on these sequences", not necessarily transcription factors
#   (hence cohesin at 72 h: Stag1/Stag2/Smc3/Rad21).
#
# [Background definition]  universe = all tested peaks (reconstructed: not stated in the emails)
# [Test status]  LOLA is not installed on this machine; syntax-checked only, never actually run
#
# [Usage]  Rscript 05_lola_region_enrichment.R query.bed universe.bed LOLACore/mm10 out
#
# [Source] emails 2021-05-06/07 (Lily Wang), 2021-09-16 (ZG)
# =============================================================================


suppressPackageStartupMessages({
  library(LOLA)
  library(GenomicRanges)
  library(data.table)
})


# Step 1 · Read regions --------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[4]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
rd <- function(f) {
  x <- fread(f, header = FALSE)
  GRanges(x$V1, IRanges(x$V2 + 1, x$V3))
}
q <- rd(a[1])
u <- rd(a[2])
u <- reduce(c(u, q))                                         # LOLA requires the query to be contained in the universe


# Step 2 · Enrichment ----------------------------------------------------------

db <- loadRegionDB(a[3])                                     # LOLACore mm10: codex, cistrome_cistrome, encode_tfbs etc.
res <- runLOLA(GRangesList(query = q), u, db, cores = 4)
res <- res[order(qValue)]


# Step 3 · Write output --------------------------------------------------------

fwrite(res, file.path(out, "LOLA_all_results.tsv"), sep = "\t")
sig <- res[qValue < 0.05, .(collection, antibody, cellType, treatment, description, filename, oddsRatio, pValueLog, qValue, support)]
fwrite(sig, file.path(out, "LOLA_qValue_lt_0.05.tsv"), sep = "\t")
message("significant region sets (q < 0.05): ", nrow(sig), " ; by collection: ", paste(names(table(sig$collection)), table(sig$collection), collapse = ", "))
