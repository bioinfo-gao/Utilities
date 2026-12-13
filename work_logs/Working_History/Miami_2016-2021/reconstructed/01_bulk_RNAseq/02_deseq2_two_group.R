#!/usr/bin/env Rscript
# Two-group differential expression, as done for Miami core projects (#189 Miyoung Shin EZH2, #202 Picon-Ruiz, IL-33 2020 ...).
# Reconstructed from Differential_RNAseq_ZG1.Rmd ("ZG modified from James", 2017-11-18): merge_featureCount, CPM filter,
# VST, PCA, DESeq_2group_wAnno (optional 2nd covariate TYPE2 -> ~ condition + type2), top-DE heatmap.
# Added from e-mail Methods: volcano plot, GSEA pre-ranked list using the DESeq2 Wald statistic.
# Usage: Rscript 02_deseq2_two_group.R <count_dir> <sample_info.csv> <out_dir> <annotation.csv|NA> <trt:ctrl> [<trt:ctrl> ...]
#   count_dir      : featureCounts directory, or one gene x sample count table (.tsv; first column gene id,
#                    e.g. RSEM genes.expected_count.tsv as used at Biogen in 2022; non-integers are rounded)
#   sample_info.csv: ID (= count file name), TYPE (group)  [, TYPE1, TYPE2 for a covariate design]
#   annotation.csv : first column gene_id (+ gene symbol etc.)
suppressPackageStartupMessages({library(DESeq2); library(edgeR); library(ggplot2); library(pheatmap); library(ggrepel)})
a <- commandArgs(TRUE); count_dir <- a[1]; info_f <- a[2]; out <- a[3]; anno_f <- a[4]; contrasts <- a[-(1:4)]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

merge_featureCount <- function(dir, pattern = "STAR_", drop = ".summary") {      # col 7 = counts of the single BAM
  fs <- setdiff(grep(pattern, dir(dir), value = TRUE), grep(drop, dir(dir), value = TRUE, fixed = TRUE))
  tabs <- lapply(fs, function(f) { t <- read.table(file.path(dir, f), header = TRUE, comment.char = "#"); setNames(t[, c(1, 7)], c("Geneid", f)) })
  m <- Reduce(function(x, y) merge(x, y, by = "Geneid", sort = FALSE), tabs)
  rownames(m) <- m$Geneid; as.matrix(m[, -1, drop = FALSE])
}
read_matrix <- function(f) {                               # text columns (transcript lists etc.) are ignored
  t <- read.delim(f, check.names = FALSE); num <- vapply(t[-1], is.numeric, TRUE)
  m <- round(as.matrix(t[-1][num])); rownames(m) <- t[[1]]; storage.mode(m) <- "integer"; m
}
raw <- if (dir.exists(count_dir)) merge_featureCount(count_dir) else read_matrix(count_dir)
info <- read.csv(info_f, stringsAsFactors = FALSE)
if (!dir.exists(count_dir)) raw <- raw[, colnames(raw) %in% info$ID, drop = FALSE]   # a matrix may hold other cell types
info <- info[match(colnames(raw), info$ID), ]; stopifnot(!anyNA(info$ID), ncol(raw) > 1)   # sample-label alignment check
anno <- if (!is.na(anno_f) && anno_f != "NA") read.csv(anno_f, stringsAsFactors = FALSE) else data.frame(gene_id = rownames(raw))

keep <- rowSums(cpm(raw) > 0.5) > 2                       # expressed (>0.5 CPM) in more than two samples
message(sprintf("CPM filter: %d -> %d genes", nrow(raw), sum(keep)))
vsd <- varianceStabilizingTransformation(raw[rowSums(raw) > 0, ])
write.csv(merge(anno, vsd, by.x = "gene_id", by.y = "row.names", all.y = TRUE), file.path(out, "norm.data.vst.csv"), row.names = FALSE)

pc <- prcomp(t(vsd)); ve <- round(100 * pc$sdev^2 / sum(pc$sdev^2), 1)
pd <- data.frame(pc$x[, 1:2], group = info$TYPE, sample = info$ID)
stopifnot(nrow(pd) == ncol(raw))                          # every sample drawn
g <- ggplot(pd, aes(PC1, PC2, colour = group)) + geom_point(size = 3) + geom_text_repel(aes(label = sample), size = 2.5) +
  labs(x = paste0("PC1 (", ve[1], "%)"), y = paste0("PC2 (", ve[2], "%)")) + theme_bw()
ggsave(file.path(out, "PCA2D.pdf"), g, width = 7, height = 5)

for (ct in contrasts) {
  tc <- strsplit(ct, ":")[[1]]; trt <- tc[1]; ctl <- tc[2]
  covar <- "TYPE2" %in% names(info)
  cd <- data.frame(condition = factor(if (covar) info$TYPE1 else info$TYPE), row.names = info$ID)
  if (covar) cd$type2 <- factor(info$TYPE2)
  # pooled dispersion from ALL samples ("Updated 04/08/2017 *use pooled variance from ALL samples*")
  dds <- DESeqDataSetFromMatrix(raw[keep, ], cd, if (covar) ~ condition + type2 else ~ condition)
  dds <- DESeq(dds)
  res <- as.data.frame(results(dds, contrast = c("condition", trt, ctl)))
  res$FoldChange <- 2^res$log2FoldChange
  ids <- info$ID[cd$condition %in% c(trt, ctl)]
  tab <- merge(anno, data.frame(gene_id = rownames(res), res, raw[rownames(res), ids, drop = FALSE], check.names = FALSE), by = "gene_id", all.y = TRUE)
  tab <- tab[order(tab$padj, tab$pvalue), ]
  write.csv(tab, file.path(out, paste0(trt, "_vs_", ctl, ".csv")), row.names = FALSE)
  # GSEA pre-ranked list: Wald statistic (sign = direction, magnitude = evidence)
  rnk <- na.omit(data.frame(id = tab[[if ("gene_name" %in% names(tab)) "gene_name" else "gene_id"]], stat = tab$stat))
  rnk <- rnk[!duplicated(rnk$id), ]; rnk <- rnk[order(-rnk$stat), ]
  write.table(rnk, file.path(out, paste0(trt, "_vs_", ctl, ".rnk")), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
  # volcano (p-values that underflow to 0 are capped so labels stay readable)
  v <- transform(tab, mlog10p = pmin(-log10(pmax(pvalue, 1e-300)), 300), sig = !is.na(padj) & padj < 0.05 & abs(log2FoldChange) > 1)
  pv <- ggplot(v, aes(log2FoldChange, mlog10p, colour = sig)) + geom_point(size = 0.6, alpha = 0.6) +
    scale_colour_manual(values = c(`FALSE` = "grey70", `TRUE` = "firebrick")) +
    labs(title = paste(trt, "vs", ctl), y = "-log10 p") + theme_bw()
  ggsave(file.path(out, paste0("volcano_", trt, "_vs_", ctl, ".pdf")), pv, width = 6, height = 5)
  # heatmap: top 50 up + top 50 down by padj, row z-score of VST values
  s <- tab[!is.na(tab$padj) & tab$padj < 0.05, ]
  top <- c(head(s$gene_id[s$log2FoldChange > 0], 50), head(s$gene_id[s$log2FoldChange < 0], 50))
  if (length(top) >= 2) pheatmap(vsd[top, ids], scale = "row", show_rownames = length(top) <= 60,
    annotation_col = data.frame(group = cd[ids, "condition"], row.names = ids),
    filename = file.path(out, paste0("heatmap_top_", trt, "_vs_", ctl, ".pdf")))
  message(sprintf("%s vs %s: padj<0.05 = %d (up %d, down %d)", trt, ctl, nrow(s), sum(s$log2FoldChange > 0), sum(s$log2FoldChange < 0)))
}
