#!/usr/bin/env Rscript
# Stromal-subtype signature scoring and clustering of PDAC samples for the Merchant lab (A. Dosch, 2020-07..09).
# Evidence: e-mail thread 2020-07-29..31 (original_recovered/10_*/d_*/2020-07_Austin_stroma_top50_genes_heatmap_cutree.txt):
#   ZG's steps: (1) drop rows with NA/blank gene symbol, (2) counts -> FPKM, (3) select/sort genes by the signature file,
#   (4) matrix-multiply FPKM by the gene signature weights, (5) divide each sample's factor scores by their sum (= "percentage"
#   of each component).  James Ban: take log2 of FPKM; top 50 weighted genes of "activated stroma" + top 50 of "normal stroma",
#   union -> heatmap of log2(FPKM); Ward hierarchical clustering, cutree(k = 3), table sample -> cluster; wider PDF, small labels.
#   2020-09-05: symbols missing from the annotation were alias differences (LHFPL6 vs LHFP) -> report unmatched genes.
# The signature/weight file came with the client's reference paper (gene weights per factor; Moffitt et al. 2015 style) and
# is not preserved -> pass your own: columns gene, factor, weight.  Pseudocount 1 in log2 is my choice (not recorded).
# Usage: Rscript 03_... <counts.csv rows=gene symbol, cols=samples> <gene_length.csv: gene,length_bp> <signature.csv: gene,factor,weight>
#        <out_dir> [activated_factor="Activated stroma"] [normal_factor="Normal stroma"] [top=50] [k=3]
suppressPackageStartupMessages(library(pheatmap))
a <- commandArgs(TRUE)
cnt <- read.csv(a[1], row.names = NULL, check.names = FALSE, stringsAsFactors = FALSE)
len <- read.csv(a[2], stringsAsFactors = FALSE); sig <- read.csv(a[3], stringsAsFactors = FALSE); out <- a[4]
act <- if (length(a) >= 5) a[5] else "Activated stroma"; nor <- if (length(a) >= 6) a[6] else "Normal stroma"
top <- if (length(a) >= 7) as.integer(a[7]) else 50; k <- if (length(a) >= 8) as.integer(a[8]) else 3
dir.create(out, showWarnings = FALSE, recursive = TRUE)
g <- cnt[[1]]; cnt <- as.matrix(cnt[, -1]); keep <- !is.na(g) & trimws(g) != ""             # step 1
cnt <- rowsum(cnt[keep, , drop = FALSE], g[keep])                                          # duplicate symbols summed
L <- len$length_bp[match(rownames(cnt), len$gene)]
cnt <- cnt[!is.na(L), , drop = FALSE]; L <- L[!is.na(L)]
fpkm <- t(t(cnt / (L / 1e3)) / (colSums(cnt) / 1e6))                                       # step 2
write.csv(fpkm, file.path(out, "FPKM.csv"))
W <- xtabs(weight ~ gene + factor, data = sig); W <- unclass(W)                            # genes x factors
miss <- setdiff(rownames(W), rownames(fpkm))
write.csv(data.frame(signature_gene_not_in_data = miss), file.path(out, "signature_genes_not_matched.csv"), row.names = FALSE)
message(sprintf("signature genes: %d, matched: %d, unmatched (check aliases): %d", nrow(W), nrow(W) - length(miss), length(miss)))
cg <- intersect(rownames(W), rownames(fpkm))                                               # step 3
S <- t(fpkm[cg, , drop = FALSE]) %*% W[cg, , drop = FALSE]                                  # step 4: samples x factors
P <- S / rowSums(S)                                                                         # step 5
write.csv(round(P, 4), file.path(out, "signature_component_fraction_per_sample.csv"))
pick <- function(f) { w <- sig[sig$factor == f & sig$gene %in% rownames(fpkm), ]; head(w$gene[order(-w$weight)], top) }
ga <- pick(act); gn <- pick(nor); gs <- unique(c(ga, gn))
message(sprintf("top genes: %d activated + %d normal = %d unique", length(ga), length(gn), length(gs)))
lg <- log2(fpkm[gs, , drop = FALSE] + 1)
hc <- hclust(dist(t(lg), method = "euclidean"), method = "ward.D2")
cls <- cutree(hc, k = k)
write.csv(data.frame(sample = names(cls), cluster = cls), file.path(out, paste0("sample_cluster_k", k, ".csv")), row.names = FALSE)
ann_r <- data.frame(row.names = gs, signature = ifelse(gs %in% ga & gs %in% gn, "both", ifelse(gs %in% ga, act, nor)))
ann_c <- data.frame(row.names = names(cls), cluster = factor(cls))
pheatmap(lg, scale = "row", cluster_cols = hc, annotation_row = ann_r, annotation_col = ann_c, cutree_cols = k,
         fontsize_col = 4, fontsize_row = 4, width = max(10, ncol(lg) / 6), height = 12,
         filename = file.path(out, paste0("heatmap_top", top, "_stroma_genes_log2FPKM.pdf")))
print(table(cluster = cls))
