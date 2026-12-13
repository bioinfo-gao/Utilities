#!/usr/bin/env Rscript
# LOLA enrichment of differential ATAC-seq regions against public region sets (Moro/Malek project, 2021).
# Evidence: e-mails 2021-05-06/07 (Lily Wang) and 2021-09-16 (ZG), original_recovered/10_*/d_*/2021-0[59]_LOLA_*.txt:
#   LOLA mm10 core database = CODEX + Cistrome + ENCODE TFBS ("only the 3rd are TF databases ... LOLA detects proteins binding
#   to the sequence, not necessarily TFs" -> explains cohesin hits Stag1/Stag2/Smc3/Rad21 at 72 h);
#   interpretation rule: "filter by qValue < 0.05, then look at the antibody, cellType and description columns"; the "filename"
#   column gives the GEO source (e.g. GSE41317). Results were also browsed on LOLAweb.
# Universe = all peaks tested (reconstruction: the e-mails do not state the universe explicitly).
# NOT tested here (LOLA not installed in the test environment) -- syntax-checked only.
# Usage: Rscript 05_... <query_regions.bed> <universe_peaks.bed> <LOLACore/mm10 dir> <out_dir>
suppressPackageStartupMessages({library(LOLA); library(GenomicRanges); library(data.table)})
a <- commandArgs(TRUE); out <- a[4]; dir.create(out, showWarnings = FALSE, recursive = TRUE)
rd <- function(f) { x <- fread(f, header = FALSE); GRanges(x$V1, IRanges(x$V2 + 1, x$V3)) }
q <- rd(a[1]); u <- rd(a[2])
u <- reduce(c(u, q))                                         # query regions must be contained in the universe
db <- loadRegionDB(a[3])                                     # LOLACore mm10: codex, cistrome_cistrome, encode_tfbs (+ others if present)
res <- runLOLA(GRangesList(query = q), u, db, cores = 4)
res <- res[order(qValue)]
fwrite(res, file.path(out, "LOLA_all_results.tsv"), sep = "\t")
sig <- res[qValue < 0.05, .(collection, antibody, cellType, treatment, description, filename, oddsRatio, pValueLog, qValue, support)]
fwrite(sig, file.path(out, "LOLA_qValue_lt_0.05.tsv"), sep = "\t")
message("significant region sets (q < 0.05): ", nrow(sig), " ; by collection: ", paste(names(table(sig$collection)), table(sig$collection), collapse = ", "))
