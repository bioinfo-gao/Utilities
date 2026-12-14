#!/usr/bin/env Rscript
# =============================================================================
# 17_deg_summary.R  --  summarize differentially expressed genes from RNASequest / QuickOmics results
# =============================================================================
#
# [Goal]
#   Turns the long "gene x comparison" table into: up/down counts per comparison, a wide logFC table across comparisons,
#   a 0/1 matrix, overlap plots, and values of genes of interest (default HTT, SMN1, SMN2) in all comparisons.
#
# [Position in the workflow]
#   16 (RNASequest) → QuickOmics object → [17 this script]
#   For joint interpretation with splicing see 05_deg_x_dsg.R
#
# [Input] positional arguments
#   $1  results.RData (objects results_long and ProteinGeneName are used)
#       or long.tsv (columns UniqueID, test, logFC, Adj.P.Value)
#   $2  gene_map.tsv (columns UniqueID, Gene.Name); pass "-" when using RData
#   $3  output directory
#   $4  optional genes of interest, default HTT,SMN1,SMN2
#   $5  optional padj threshold, default 0.05
#   $6  optional |logFC| threshold, default 0.585 (1.5-fold)
#
# [Output] deg_counts.tsv, deg_logFC_wide.csv, deg_binary.csv,
#          genes_of_interest.csv, deg_upset.pdf
#
# [Steps]
#   Step 1  read arguments and data
#   Step 2  select significant genes and count
#   Step 3  wide logFC table and 0/1 matrix
#   Step 4  genes of interest, overlap plot
#
# [Source] quickOmics.R, 12145.R
# =============================================================================


# Step 1 · Arguments and input -------------------------------------------------

a <- commandArgs(TRUE)
stopifnot(length(a) >= 3)
genes <- strsplit(if (length(a) >= 4) a[4] else "HTT,SMN1,SMN2", ",")[[1]]
padj <- as.numeric(if (length(a) >= 5) a[5] else 0.05)
lfc <- as.numeric(if (length(a) >= 6) a[6] else 0.585)

if (grepl("\\.RData$", a[1], ignore.case = TRUE)) {
  e <- new.env()                       # Load into a separate environment to keep the workspace clean
  load(a[1], e)
  d <- as.data.frame(e$results_long)
  map <- as.data.frame(e$ProteinGeneName)
} else d <- read.delim(a[1])
if (a[2] != "-") map <- read.delim(a[2])      # Use gene_map if given
stopifnot(all(c("UniqueID", "test", "logFC", "Adj.P.Value") %in% names(d)), all(c("UniqueID", "Gene.Name") %in% names(map)))

dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
out <- function(f) file.path(a[3], f)         # Build output path


# Step 2 · Significant genes and counts ----------------------------------------

tests <- unique(as.character(d$test))                          # All comparison names
sig <- d[which(d$Adj.P.Value < padj & abs(d$logFC) > lfc), ]   # which() also drops NA
counts <- data.frame(comparison = tests,
  tested = sapply(tests, function(t) sum(d$test == t & !is.na(d$Adj.P.Value))),   # Number actually tested
  up     = sapply(tests, function(t) sum(sig$test == t & sig$logFC > 0)),
  down   = sapply(tests, function(t) sum(sig$test == t & sig$logFC < 0)))
write.table(counts, out("deg_counts.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)


# Step 3 · Wide table and 0/1 matrix -------------------------------------------
# Only genes significant in at least one comparison; non-significant cells are NA

ids <- unique(as.character(sig$UniqueID))
wide <- sapply(tests, function(t) {
  s <- sig[sig$test == t, ]
  s$logFC[match(ids, s$UniqueID)]
})
wide <- matrix(wide, nrow = length(ids), dimnames = list(NULL, tests))   # Keep matrix form even with a single gene
ann <- data.frame(UniqueID = ids, Gene.Name = map$Gene.Name[match(ids, map$UniqueID)])
write.csv(cbind(ann, wide), out("deg_logFC_wide.csv"), row.names = FALSE)

bin <- 1 * !is.na(wide)
write.csv(cbind(ann, bin), out("deg_binary.csv"), row.names = FALSE)


# Step 4 · Genes of interest and overlap plot ----------------------------------

# Genes of interest: list values in all comparisons, significant or not
g <- d[d$UniqueID %in% map$UniqueID[map$Gene.Name %in% genes], c("UniqueID", "test", "logFC", "Adj.P.Value")]
g$Gene.Name <- map$Gene.Name[match(g$UniqueID, map$UniqueID)]
write.csv(g, out("genes_of_interest.csv"), row.names = FALSE)

if (length(tests) > 1 && length(ids) && requireNamespace("UpSetR", quietly = TRUE)) {
  pdf(out("deg_upset.pdf"), width = 10, height = 6, onefile = FALSE)
  print(UpSetR::upset(as.data.frame(bin, check.names = FALSE), nsets = length(tests), order.by = "freq"))
  invisible(dev.off())
} else message("UpSet plot skipped (one comparison, no DEG, or UpSetR missing)")

print(counts, row.names = FALSE)
