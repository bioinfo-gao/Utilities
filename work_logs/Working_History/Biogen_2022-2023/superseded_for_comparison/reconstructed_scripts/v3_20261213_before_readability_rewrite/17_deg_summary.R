#!/usr/bin/env Rscript
# DEG summary from the long DE table of a RNASequest/QuickOmics object (from quickOmics.R and 12145.R).
# Usage: 17_deg_summary.R <results.RData|long.tsv> <gene_map.tsv|-> <out_dir> [genes=HTT,SMN1,SMN2] [padj=0.05] [lfc=0.585]
#   RData: uses objects results_long and ProteinGeneName; tsv: columns UniqueID test logFC Adj.P.Value
#   gene_map: UniqueID, Gene.Name ("-" when taken from the RData)
a <- commandArgs(TRUE); stopifnot(length(a) >= 3)
genes <- strsplit(if (length(a) >= 4) a[4] else "HTT,SMN1,SMN2", ",")[[1]]
padj <- as.numeric(if (length(a) >= 5) a[5] else 0.05); lfc <- as.numeric(if (length(a) >= 6) a[6] else 0.585)
if (grepl("\\.RData$", a[1], ignore.case = TRUE)) {
  e <- new.env(); load(a[1], e); d <- as.data.frame(e$results_long); map <- as.data.frame(e$ProteinGeneName)
} else d <- read.delim(a[1])
if (a[2] != "-") map <- read.delim(a[2])
stopifnot(all(c("UniqueID", "test", "logFC", "Adj.P.Value") %in% names(d)), all(c("UniqueID", "Gene.Name") %in% names(map)))
dir.create(a[3], showWarnings = FALSE, recursive = TRUE); out <- function(f) file.path(a[3], f)
tests <- unique(as.character(d$test))
sig <- d[which(d$Adj.P.Value < padj & abs(d$logFC) > lfc), ]
counts <- data.frame(comparison = tests,
  tested = sapply(tests, function(t) sum(d$test == t & !is.na(d$Adj.P.Value))),
  up = sapply(tests, function(t) sum(sig$test == t & sig$logFC > 0)),
  down = sapply(tests, function(t) sum(sig$test == t & sig$logFC < 0)))
write.table(counts, out("deg_counts.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
ids <- unique(as.character(sig$UniqueID))
wide <- sapply(tests, function(t) { s <- sig[sig$test == t, ]; s$logFC[match(ids, s$UniqueID)] })
wide <- matrix(wide, nrow = length(ids), dimnames = list(NULL, tests))
ann <- data.frame(UniqueID = ids, Gene.Name = map$Gene.Name[match(ids, map$UniqueID)])
write.csv(cbind(ann, wide), out("deg_logFC_wide.csv"), row.names = FALSE)
bin <- 1 * !is.na(wide)
write.csv(cbind(ann, bin), out("deg_binary.csv"), row.names = FALSE)
g <- d[d$UniqueID %in% map$UniqueID[map$Gene.Name %in% genes], c("UniqueID", "test", "logFC", "Adj.P.Value")]
g$Gene.Name <- map$Gene.Name[match(g$UniqueID, map$UniqueID)]
write.csv(g, out("genes_of_interest.csv"), row.names = FALSE)   # all comparisons, significant or not
if (length(tests) > 1 && length(ids) && requireNamespace("UpSetR", quietly = TRUE)) {
  pdf(out("deg_upset.pdf"), width = 10, height = 6, onefile = FALSE)
  print(UpSetR::upset(as.data.frame(bin, check.names = FALSE), nsets = length(tests), order.by = "freq")); invisible(dev.off())
} else message("UpSet plot skipped (one comparison, no DEG, or UpSetR missing)")
print(counts, row.names = FALSE)
