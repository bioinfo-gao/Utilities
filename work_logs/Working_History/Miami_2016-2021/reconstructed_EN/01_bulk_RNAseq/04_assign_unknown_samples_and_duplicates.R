#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 04  --  assign samples of unknown tissue type and find duplicate libraries
# =============================================================================
#
# [Goal]
#   Abreu/Burgueno IBD cohort #2 (2020-03): 5 samples had tissue type "NA"; assigned using PCA and
#   hierarchical clustering; duplicate libraries were also found (e.g. 73_S45 and 73-r_S62).
#
# [Position in the workflow]
#   norm.data.vst.csv from 02 → [04 this script] → confirm by hand, edit sample table, rerun 02
#
# [Input]
#   $1  vst.csv          gene x sample, first column gene_id
#   $2  sample_info.csv  columns ID, TISSUE (NA = unknown)
#   $3  output directory
#
# [Output]
#   assigned_unknown_tissue.csv       inferred tissue of unknown samples
#   hclust_samples.pdf                sample dendrogram
#   possible_duplicate_libraries.csv  suspected duplicate sample pairs
#
# [Steps]
#   Step 1  read data
#   Step 2  nearest-centroid classification (first 5 PCs of highly variable genes)
#   Step 3  dendrogram
#   Step 4  find duplicates by correlation
#
# [Criterion]  Pearson r > 0.995 is flagged as suspected duplicate. Flag only, never auto-delete.
#
# [Usage]  Rscript 04_assign_unknown_samples_and_duplicates.R vst.csv sample_info.csv out
#
# [Source] email 17e2e1331d5a305b (code not preserved; rebuilt from the description)
# =============================================================================


suppressPackageStartupMessages({
  library(ggplot2)
})


# Step 1 · Read data -----------------------------------------------------------

a <- commandArgs(TRUE)
dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
v <- read.csv(a[1], row.names = 1, check.names = FALSE)
v <- as.matrix(v[, sapply(v, is.numeric)])                  # Drop annotation text columns
info <- read.csv(a[2], stringsAsFactors = FALSE)
info <- info[match(colnames(v), info$ID), ]                 # Align to the matrix column order


# Step 2 · Nearest-centroid classification -------------------------------------

top <- order(apply(v, 1, var), decreasing = TRUE)[1:min(2000, nrow(v))]     # The 2000 most variable genes
pc <- prcomp(t(v[top, ]))$x[, 1:5]
known <- !is.na(info$TISSUE) & info$TISSUE != "NA"
cent <- apply(pc[known, ], 2, function(x) tapply(x, info$TISSUE[known], mean))   # Centroid of each known tissue

# Assign each unknown sample to the closest centroid (Euclidean)
assign <- sapply(which(!known), function(i) {
  d <- apply(cent, 1, function(c) sqrt(sum((pc[i, ] - c)^2)))
  names(which.min(d))
})
out <- data.frame(ID = info$ID[!known], assigned_tissue = assign)
write.csv(out, file.path(a[3], "assigned_unknown_tissue.csv"), row.names = FALSE)
print(out)


# Step 3 · Dendrogram (visual check of the assignment) -------------------------

hc <- hclust(as.dist(1 - cor(v[top, ])), "average")         # Distance = 1 - correlation
pdf(file.path(a[3], "hclust_samples.pdf"), width = 14, height = 6)
plot(hc, labels = paste0(info$ID, " [", info$TISSUE, "]"), cex = 0.6)
dev.off()


# Step 4 · Suspected duplicate libraries ---------------------------------------

r <- cor(v[top, ])
r[lower.tri(r, diag = TRUE)] <- NA                          # Look at each pair once
dup <- which(r > 0.995, arr.ind = TRUE)
write.csv(data.frame(s1 = colnames(v)[dup[, 1]], s2 = colnames(v)[dup[, 2]], r = r[dup]), file.path(a[3], "possible_duplicate_libraries.csv"), row.names = FALSE)
