#!/usr/bin/env Rscript
# Per-batch and merged tables of down-regulated genes (DEG) for compound-vs-DMSO comparisons, in the layouts requested by
# two colleagues in 2023-07 ("Magnus" and "Jessica" folders).
# Reconstructed from 01_Projects/TST12086/code/12086.R l.1174-1757 ("run.04.DEG_counts_plot_ranking_batch123..."):
#  - input: one DESeq2-style tsv per comparison (columns UniqueID, Gene.Name, log2FoldChange, padj), files named
#    "<comparison>vs<control>.tsv" in each batch's Omics_DEG folder; only the 3x-IC50 comparisons were used
#  - "reduced" = padj < 0.05 & log2FoldChange < -0.585 (1.5-fold down; the code comment says reduction only, chosen 2023-07-01)
#  - two comparisons were dropped as outliers ("more than 1 thousand reduced genes") -> here --exclude
#  - Magnus layout: per batch, the reduced-gene lists side by side (columns cbind-filled with NA, rows NOT aligned by gene)
#  - Jessica layout: per batch, full join by Gene.Name, one log2FC column per comparison
#  - merged layout: all batches, full join by UniqueID of reduced genes; then for every gene reduced anywhere, its log2FC and
#    padj in EVERY comparison (so a gene reduced in one batch shows its non-significant value in the others)
# Changes vs original: thresholds are parameters; padj columns are suffixed per comparison (the original's merge produced
# padj.x / padj.y duplicates); per-comparison counts written as a table and bar chart.
# Usage: Rscript 10_reduced_deg_batch_tables.R --design deg_design.tsv --out_dir OUT [--lfc -0.585 --padj 0.05 --exclude a,b]
#   deg_design.tsv columns: batch  comparison  file
suppressPackageStartupMessages({library(tidyverse); library(data.table)})
parse_cli <- function(defaults) {   # minimal --key value / --key=value parser (no optparse dependency)
  a <- commandArgs(TRUE); o <- defaults; i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i]); v <- NA
    if (grepl("=", k)) { v <- sub("^[^=]*=", "", k); k <- sub("=.*$", "", k) } else { v <- a[i + 1]; i <- i + 1 }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v; i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}
opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, lfc = -0.585, padj = 0.05, exclude = ""))
for (d in c("Magnus", "Jessica", "merged")) dir.create(file.path(opt$out_dir, d), recursive = TRUE, showWarnings = FALSE)
des <- fread(opt$design) %>% mutate(batch = as.character(batch))
excl <- strsplit(opt$exclude, ",")[[1]]
if (length(excl)) { message("excluded: ", paste(intersect(excl, des$comparison), collapse = ", ")); des <- filter(des, !comparison %in% excl) }
stopifnot(!anyDuplicated(des$comparison))
tabs <- setNames(lapply(des$file, function(f) fread(f, select = c("UniqueID", "Gene.Name", "log2FoldChange", "padj"))), des$comparison)
red <- lapply(tabs, function(t) t[which(t$log2FoldChange < opt$lfc & t$padj < opt$padj), ])
cnt <- tibble(batch = des$batch, comparison = des$comparison, n_tested = map_int(tabs, nrow), n_reduced = map_int(red, nrow))
fwrite(cnt, file.path(opt$out_dir, "n_reduced_per_comparison.csv")); print(cnt)

cbind_fill <- function(lst) {          # rowr::cbind.fill(fill = NA) replacement
  n <- max(c(0, map_int(lst, nrow)))
  bind_cols(lapply(lst, function(x) { x <- as.data.frame(x); x[seq_len(n), , drop = FALSE] }), .name_repair = "minimal")
}
for (b in unique(des$batch)) {
  cm <- des$comparison[des$batch == b]
  mag <- cbind_fill(lapply(seq_along(cm), function(i) {
    x <- red[[cm[i]]][, c("UniqueID", "Gene.Name", "log2FoldChange")]
    setNames(x, c("UniqueID", "Gene.Name", sprintf("Index%d_%s_Batch%s_log2FoldChange", i, cm[i], b)))
  }))
  write.csv(mag, file.path(opt$out_dir, "Magnus", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE, na = "")
  jes <- reduce(lapply(cm, function(c) red[[c]][, .(Gene.Name, log2FoldChange)] %>%
                         group_by(Gene.Name) %>% slice_min(log2FoldChange, n = 1, with_ties = FALSE) %>% ungroup() %>%
                         rename(!!paste0(c, "_log2FoldChange") := log2FoldChange)),
                full_join, by = "Gene.Name")
  write.csv(jes, file.path(opt$out_dir, "Jessica", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE)
}
detected <- unique(unlist(lapply(red, `[[`, "UniqueID")))
full <- reduce(lapply(des$comparison, function(c) tabs[[c]][UniqueID %in% detected, .(UniqueID, Gene.Name, log2FoldChange, padj)] %>%
                        rename(!!paste0(c, "_log2FoldChange") := log2FoldChange, !!paste0(c, "_padj") := padj)),
               function(x, y) full_join(x, y, by = "UniqueID") %>%
                 mutate(Gene.Name = coalesce(Gene.Name.x, Gene.Name.y)) %>% select(-Gene.Name.x, -Gene.Name.y))
full <- as.data.frame(relocate(full, UniqueID, Gene.Name))
hit <- vapply(des$comparison, function(c)
  coalesce(full[[paste0(c, "_log2FoldChange")]] < opt$lfc & full[[paste0(c, "_padj")]] < opt$padj, FALSE), logical(nrow(full)))
full$n_comparisons_reduced <- rowSums(matrix(hit, nrow = nrow(full)))
full <- full[order(-full$n_comparisons_reduced), ]
write.csv(full, file.path(opt$out_dir, "merged", "all_batches_reduced_genes_full_values.csv"), row.names = FALSE)
message(sprintf("genes reduced in >= 1 comparison: %d", length(detected)))
g <- ggplot(cnt, aes(fct_reorder(comparison, n_reduced), n_reduced, fill = batch)) + geom_col() + coord_flip() +
  labs(x = NULL, y = sprintf("Reduced genes (padj < %s, log2FC < %s)", opt$padj, opt$lfc)) + theme_bw()
ggsave(file.path(opt$out_dir, "n_reduced_per_comparison.pdf"), g, width = 8, height = 0.25 * nrow(cnt) + 2)
