#!/usr/bin/env Rscript
# Abreu/Burgueno IBD cohort #2 (2020-03): five samples with tissue type "NA" were assigned by PCA + hierarchical clustering,
# and duplicated libraries (e.g. 73_S45 / 73-r_S62) were flagged. Evidence: e-mail 17e2e1331d5a305b (code not preserved).
# This reconstruction: nearest-centroid on the top PCs of VST data + correlation-based duplicate detection.
# Usage: Rscript 04_... <vst.csv (genes x samples, first col gene_id)> <sample_info.csv: ID,TISSUE (NA = unknown)> <out_dir>
suppressPackageStartupMessages({library(ggplot2)})
a <- commandArgs(TRUE); dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
v <- read.csv(a[1], row.names = 1, check.names = FALSE); v <- as.matrix(v[, sapply(v, is.numeric)])
info <- read.csv(a[2], stringsAsFactors = FALSE); info <- info[match(colnames(v), info$ID), ]
top <- order(apply(v, 1, var), decreasing = TRUE)[1:min(2000, nrow(v))]
pc <- prcomp(t(v[top, ]))$x[, 1:5]
known <- !is.na(info$TISSUE) & info$TISSUE != "NA"
cent <- apply(pc[known, ], 2, function(x) tapply(x, info$TISSUE[known], mean))
assign <- sapply(which(!known), function(i) { d <- apply(cent, 1, function(c) sqrt(sum((pc[i, ] - c)^2))); names(which.min(d)) })
out <- data.frame(ID = info$ID[!known], assigned_tissue = assign)
write.csv(out, file.path(a[3], "assigned_unknown_tissue.csv"), row.names = FALSE); print(out)
hc <- hclust(as.dist(1 - cor(v[top, ])), "average")
pdf(file.path(a[3], "hclust_samples.pdf"), width = 14, height = 6); plot(hc, labels = paste0(info$ID, " [", info$TISSUE, "]"), cex = 0.6); dev.off()
r <- cor(v[top, ]); r[lower.tri(r, diag = TRUE)] <- NA
dup <- which(r > 0.995, arr.ind = TRUE)            # threshold: near-identical libraries; inspect, do not auto-drop
write.csv(data.frame(s1 = colnames(v)[dup[, 1]], s2 = colnames(v)[dup[, 2]], r = r[dup]), file.path(a[3], "possible_duplicate_libraries.csv"), row.names = FALSE)
