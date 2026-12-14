#!/usr/bin/env Rscript
# =============================================================================
# 10_reduced_deg_batch_tables.R  --  per-batch and combined tables of down-regulated genes (reduced DEG)
# =============================================================================
#
# [Goal]
#   Which genes drop in compound vs DMSO (the concern is off-target loss of expression; down only).
#   One set in each of the two layouts requested by two colleagues in 2023-07, plus a full-value table of three batches.
#
# [Position in the workflow]
#   DESeq2 result table of each comparison → [10 this script]
#   For joint interpretation with splicing see 05_deg_x_dsg.R
#
# [Input] --design deg_design.tsv, columns: batch  comparison  file
#   file is the DESeq2 tsv of one comparison with UniqueID, Gene.Name, log2FoldChange, padj
#   (only the 3x-IC50 dose comparisons were used then)
#
# [Output] --out_dir
#   n_reduced_per_comparison.csv / .pdf   down-regulated genes per comparison
#   Magnus/batch<b>_reduced_expression.csv   gene lists of comparisons side by side (rows do not correspond)
#   Jessica/batch<b>_reduced_expression.csv  aligned by gene name, one log2FC column per comparison
#   merged/all_batches_reduced_genes_full_values.csv
#       Genes down in any comparison, with their log2FC and padj in all comparisons (including non-significant values)
#
# [Steps]
#   Step 0  load packages, read arguments and design table
#   Step 1  read all DESeq2 tables, select down-regulated genes, count
#   Step 2  Magnus and Jessica layouts per batch
#   Step 3  combined full-value table
#   Step 4  bar plot of counts
#
# [Definition of down]  padj < 0.05 and log2FC < -0.585 (down to about 2/3, 1.5-fold)
#   Two outlier comparisons (over a thousand down genes) were removed then; use --exclude here.
#
# [Differences from the original code]
#   Thresholds became arguments; padj columns get a comparison suffix (the original merge produced padj.x / padj.y clashes); count table and bar plot added.
#
# [Usage]
#   Rscript 10_reduced_deg_batch_tables.R --design deg_design.tsv --out_dir deg_tables \
#           [--lfc -0.585 --padj 0.05 --exclude cmpX_3x,cmpY_3x]
#
# [Source] 01_Projects/TST12086/code/12086.R lines 1174-1757 ("run.04.DEG_counts_plot_ranking_batch123...")
# =============================================================================


# Step 0 · Load packages, read arguments and design table ----------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling and plotting
  library(data.table)   # fread and data.table syntax
})

# Parse --key value / --key=value. Arguments with NA default are required
parse_cli <- function(defaults) {
  a <- commandArgs(TRUE)
  o <- defaults
  i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i])
    v <- NA
    if (grepl("=", k)) {
      v <- sub("^[^=]*=", "", k)
      k <- sub("=.*$", "", k)
    } else {
      v <- a[i + 1]
      i <- i + 1
    }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v
    i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}

opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, lfc = -0.585, padj = 0.05, exclude = ""))
for (d in c("Magnus", "Jessica", "merged")) dir.create(file.path(opt$out_dir, d), recursive = TRUE, showWarnings = FALSE)

des <- fread(opt$design) %>% mutate(batch = as.character(batch))
excl <- strsplit(opt$exclude, ",")[[1]]
if (length(excl)) {
  message("excluded: ", paste(intersect(excl, des$comparison), collapse = ", "))   # Print what was actually removed
  des <- filter(des, !comparison %in% excl)
}
stopifnot(!anyDuplicated(des$comparison))


# Step 1 · Read tables, select down-regulated genes ----------------------------

tabs <- setNames(lapply(des$file, function(f) fread(f, select = c("UniqueID", "Gene.Name", "log2FoldChange", "padj"))), des$comparison)
red <- lapply(tabs, function(t) t[which(t$log2FoldChange < opt$lfc & t$padj < opt$padj), ])   # which() also drops NA

cnt <- tibble(batch = des$batch, comparison = des$comparison, n_tested = map_int(tabs, nrow), n_reduced = map_int(red, nrow))
fwrite(cnt, file.path(opt$out_dir, "n_reduced_per_comparison.csv"))
print(cnt)


# Step 2 · Two per-batch layouts -----------------------------------------------

# Bind tables with different row numbers side by side, padding short ones with NA (replaces rowr::cbind.fill)
cbind_fill <- function(lst) {
  n <- max(c(0, map_int(lst, nrow)))
  bind_cols(lapply(lst, function(x) {
    x <- as.data.frame(x)
    x[seq_len(n), , drop = FALSE]
  }), .name_repair = "minimal")
}

for (b in unique(des$batch)) {
  cm <- des$comparison[des$batch == b]

  # Magnus layout: three columns per comparison (ID, gene, log2FC), lists side by side
  mag <- cbind_fill(lapply(seq_along(cm), function(i) {
    x <- red[[cm[i]]][, c("UniqueID", "Gene.Name", "log2FoldChange")]
    setNames(x, c("UniqueID", "Gene.Name", sprintf("Index%d_%s_Batch%s_log2FoldChange", i, cm[i], b)))
  }))
  write.csv(mag, file.path(opt$out_dir, "Magnus", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE, na = "")

  # Jessica layout: full join by gene name; for genes with several rows take the smallest log2FC
  jes <- reduce(lapply(cm, function(c) red[[c]][, .(Gene.Name, log2FoldChange)] %>%
                         group_by(Gene.Name) %>% slice_min(log2FoldChange, n = 1, with_ties = FALSE) %>% ungroup() %>%
                         rename(!!paste0(c, "_log2FoldChange") := log2FoldChange)),
                full_join, by = "Gene.Name")
  write.csv(jes, file.path(opt$out_dir, "Jessica", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE)
}


# Step 3 · Combined full-value table -------------------------------------------

# IDs of genes down in any comparison
detected <- unique(unlist(lapply(red, `[[`, "UniqueID")))

# Take their values from the full (unfiltered) results, join by UniqueID per comparison; gene name from the non-missing one
full <- reduce(lapply(des$comparison, function(c) tabs[[c]][UniqueID %in% detected, .(UniqueID, Gene.Name, log2FoldChange, padj)] %>%
                        rename(!!paste0(c, "_log2FoldChange") := log2FoldChange, !!paste0(c, "_padj") := padj)),
               function(x, y) full_join(x, y, by = "UniqueID") %>%
                 mutate(Gene.Name = coalesce(Gene.Name.x, Gene.Name.y)) %>% select(-Gene.Name.x, -Gene.Name.y))
full <- as.data.frame(relocate(full, UniqueID, Gene.Name))

# Add a column: in how many comparisons the gene meets the down criterion; sort by it, descending
hit <- vapply(des$comparison, function(c)
  coalesce(full[[paste0(c, "_log2FoldChange")]] < opt$lfc & full[[paste0(c, "_padj")]] < opt$padj, FALSE), logical(nrow(full)))
full$n_comparisons_reduced <- rowSums(matrix(hit, nrow = nrow(full)))
full <- full[order(-full$n_comparisons_reduced), ]

write.csv(full, file.path(opt$out_dir, "merged", "all_batches_reduced_genes_full_values.csv"), row.names = FALSE)
message(sprintf("genes reduced in >= 1 comparison: %d", length(detected)))


# Step 4 · Bar plot of counts --------------------------------------------------

g <- ggplot(cnt, aes(fct_reorder(comparison, n_reduced), n_reduced, fill = batch)) +
  geom_col() +
  coord_flip() +
  labs(x = NULL, y = sprintf("Reduced genes (padj < %s, log2FC < %s)", opt$padj, opt$lfc)) +
  theme_bw()
ggsave(file.path(opt$out_dir, "n_reduced_per_comparison.pdf"), g, width = 8, height = 0.25 * nrow(cnt) + 2)
