#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 02  --  two-group differential expression (DESeq2) + PCA, volcano, heatmap, GSEA rank file
# =============================================================================
#
# [Goal]
#   Standard downstream analysis for Miami core facility projects (#189 Miyoung Shin EZH2, #202 Picon-Ruiz,
#   IL-33 2020, etc.). Several "treatment:control" comparisons can be given at once.
#
# [Position in the workflow]
#   Count/ from 01  →  [02 this script]  →  .rnk  →  03_gsea_preranked.sh / 05_fgsea
#                                  →  norm.data.vst.csv →  04 (sample identity assignment)
#
# [Input] positional arguments
#   count_dir        featureCounts directory; or one gene x sample count table (.tsv, first column gene ID,
#                    e.g. the RSEM genes.expected_count.tsv used by Biogen in 2022; decimals are rounded)
#   sample_info.csv  columns ID (= count file name), TYPE (group); add TYPE1, TYPE2 for covariates
#   out_dir
#   annotation.csv   first column gene_id (plus gene name etc.); NA if none
#   trt:ctrl ...     one or more comparisons
#
# [Output]
#   norm.data.vst.csv                   VST-normalized matrix
#   PCA2D.pdf
#   Per comparison: <trt>_vs_<ctl>.csv / .rnk, volcano_*.pdf, heatmap_top_*.pdf
#
# [Steps]
#   Step 0  load packages, read arguments
#   Step 1  read counts and sample table, check sample alignment
#   Step 2  CPM filter, VST, PCA
#   Step 3  per comparison: DESeq2 → result table → rnk → volcano → heatmap
#
# [Definitions]
#   Expression filter   more than 2 samples with CPM > 0.5
#   Dispersion          estimated on all samples (pooled), not only the two groups compared
#   Covariate           design is ~ condition + type2 when the sample table has TYPE2
#   Volcano coloring    padj < 0.05 and |log2FC| > 1
#
# [Usage]
#   Rscript 02_deseq2_two_group.R <count_dir> <sample_info.csv> <out_dir> <annotation.csv|NA> <trt:ctrl> [<trt:ctrl> ...]
#
# [Source] Rebuilt from Differential_RNAseq_ZG1.Rmd ("ZG modified from James", 2017-11-18);
#          volcano plot and Wald-statistic rnk added according to the Methods in email.
# =============================================================================


# Step 0 · Load packages, read arguments ---------------------------------------

suppressPackageStartupMessages({
  library(DESeq2)      # Differential expression, VST
  library(edgeR)       # Only cpm() is used, for filtering
  library(ggplot2)     # PCA, volcano
  library(pheatmap)    # Heatmap
  library(ggrepel)     # Non-overlapping sample labels
})

a <- commandArgs(TRUE)
count_dir <- a[1]
info_f <- a[2]
out <- a[3]
anno_f <- a[4]
contrasts <- a[-(1:4)]          # Arguments from the 5th onward are comparisons
dir.create(out, recursive = TRUE, showWarnings = FALSE)


# Step 1 · Read counts and sample table ----------------------------------------

# Read a featureCounts directory: one file per sample, counts in column 7, merged by Geneid
merge_featureCount <- function(dir, pattern = "STAR_", drop = ".summary") {
  fs <- setdiff(grep(pattern, dir(dir), value = TRUE), grep(drop, dir(dir), value = TRUE, fixed = TRUE))
  tabs <- lapply(fs, function(f) {
    t <- read.table(file.path(dir, f), header = TRUE, comment.char = "#")
    setNames(t[, c(1, 7)], c("Geneid", f))              # Column name = file name; must match ID in the sample table
  })
  m <- Reduce(function(x, y) merge(x, y, by = "Geneid", sort = FALSE), tabs)
  rownames(m) <- m$Geneid
  as.matrix(m[, -1, drop = FALSE])
}

# Read an existing count matrix: text columns (transcript lists etc.) ignored, decimals rounded
read_matrix <- function(f) {
  t <- read.delim(f, check.names = FALSE)
  num <- vapply(t[-1], is.numeric, TRUE)
  m <- round(as.matrix(t[-1][num]))
  rownames(m) <- t[[1]]
  storage.mode(m) <- "integer"
  m
}

raw <- if (dir.exists(count_dir)) merge_featureCount(count_dir) else read_matrix(count_dir)
info <- read.csv(info_f, stringsAsFactors = FALSE)
if (!dir.exists(count_dir)) raw <- raw[, colnames(raw) %in% info$ID, drop = FALSE]   # The matrix may contain other cell types

# Reorder the sample table to the count matrix columns; stop on mismatch (prevents label swaps)
info <- info[match(colnames(raw), info$ID), ]
stopifnot(!anyNA(info$ID), ncol(raw) > 1)

anno <- if (!is.na(anno_f) && anno_f != "NA") read.csv(anno_f, stringsAsFactors = FALSE) else data.frame(gene_id = rownames(raw))


# Step 2 · Filter, VST, PCA ----------------------------------------------------

keep <- rowSums(cpm(raw) > 0.5) > 2                       # CPM > 0.5 in 3 or more samples
message(sprintf("CPM filter: %d -> %d genes", nrow(raw), sum(keep)))

vsd <- varianceStabilizingTransformation(raw[rowSums(raw) > 0, ])    # For plotting and display only
write.csv(merge(anno, vsd, by.x = "gene_id", by.y = "row.names", all.y = TRUE), file.path(out, "norm.data.vst.csv"), row.names = FALSE)

pc <- prcomp(t(vsd))
ve <- round(100 * pc$sdev^2 / sum(pc$sdev^2), 1)          # Percent variance explained by each principal component
pd <- data.frame(pc$x[, 1:2], group = info$TYPE, sample = info$ID)
stopifnot(nrow(pd) == ncol(raw))                          # Every sample is plotted
g <- ggplot(pd, aes(PC1, PC2, colour = group)) +
  geom_point(size = 3) +
  geom_text_repel(aes(label = sample), size = 2.5) +
  labs(x = paste0("PC1 (", ve[1], "%)"), y = paste0("PC2 (", ve[2], "%)")) +
  theme_bw()
ggsave(file.path(out, "PCA2D.pdf"), g, width = 7, height = 5)


# Step 3 · Per comparison ------------------------------------------------------

for (ct in contrasts) {
  tc <- strsplit(ct, ":")[[1]]
  trt <- tc[1]
  ctl <- tc[2]                                  # The control group is the denominator

  # 3a. Design. Pooled dispersion: all samples go into the fit (practice since 2017-04-08)
  covar <- "TYPE2" %in% names(info)
  cd <- data.frame(condition = factor(if (covar) info$TYPE1 else info$TYPE), row.names = info$ID)
  if (covar) cd$type2 <- factor(info$TYPE2)

  dds <- DESeqDataSetFromMatrix(raw[keep, ], cd, if (covar) ~ condition + type2 else ~ condition)
  dds <- DESeq(dds)
  res <- as.data.frame(results(dds, contrast = c("condition", trt, ctl)))
  res$FoldChange <- 2^res$log2FoldChange

  # 3b. Result table = annotation + statistics + raw counts of the two groups, sorted by padj
  ids <- info$ID[cd$condition %in% c(trt, ctl)]
  tab <- merge(anno, data.frame(gene_id = rownames(res), res, raw[rownames(res), ids, drop = FALSE], check.names = FALSE), by = "gene_id", all.y = TRUE)
  tab <- tab[order(tab$padj, tab$pvalue), ]
  write.csv(tab, file.path(out, paste0(trt, "_vs_", ctl, ".csv")), row.names = FALSE)

  # 3c. GSEA pre-ranked file: Wald statistic (sign = direction, magnitude = strength of evidence)
  rnk <- na.omit(data.frame(id = tab[[if ("gene_name" %in% names(tab)) "gene_name" else "gene_id"]], stat = tab$stat))
  rnk <- rnk[!duplicated(rnk$id), ]
  rnk <- rnk[order(-rnk$stat), ]
  write.table(rnk, file.path(out, paste0(trt, "_vs_", ctl, ".rnk")), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)

  # 3d. Volcano. p values that underflow to 0 are capped at 300, otherwise labels collapse into a band
  v <- transform(tab, mlog10p = pmin(-log10(pmax(pvalue, 1e-300)), 300), sig = !is.na(padj) & padj < 0.05 & abs(log2FoldChange) > 1)
  pv <- ggplot(v, aes(log2FoldChange, mlog10p, colour = sig)) +
    geom_point(size = 0.6, alpha = 0.6) +
    scale_colour_manual(values = c(`FALSE` = "grey70", `TRUE` = "firebrick")) +
    labs(title = paste(trt, "vs", ctl), y = "-log10 p") +
    theme_bw()
  ggsave(file.path(out, paste0("volcano_", trt, "_vs_", ctl, ".pdf")), pv, width = 6, height = 5)

  # 3e. Heatmap: top 50 up + top 50 down among padj < 0.05, VST values z-scored by row
  s <- tab[!is.na(tab$padj) & tab$padj < 0.05, ]
  top <- c(head(s$gene_id[s$log2FoldChange > 0], 50), head(s$gene_id[s$log2FoldChange < 0], 50))
  if (length(top) >= 2) pheatmap(vsd[top, ids], scale = "row", show_rownames = length(top) <= 60,
    annotation_col = data.frame(group = cd[ids, "condition"], row.names = ids),
    filename = file.path(out, paste0("heatmap_top_", trt, "_vs_", ctl, ".pdf")))

  message(sprintf("%s vs %s: padj<0.05 = %d (up %d, down %d)", trt, ctl, nrow(s), sum(s$log2FoldChange > 0), sum(s$log2FoldChange < 0)))
}
