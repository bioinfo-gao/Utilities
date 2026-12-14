#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 03  --  pancreatic cancer (PDAC) stroma subtype scoring and sample clustering
# =============================================================================
#
# [Goal]
#   Merchant lab (A. Dosch, 2020-07 to 09): proportion of "activated stroma" and "normal stroma"
#   signatures in each sample, and grouping of samples by signature genes.
#
# [Position in the workflow]
#   Gene count matrix + signature weight table (from the client's reference paper) → [03 this script]
#
# [Input] positional arguments
#   $1  counts.csv       rows = gene symbol, columns = samples
#   $2  gene_length.csv  gene, length_bp
#   $3  signature.csv    gene, factor, weight (supply your own; the original file was not preserved)
#   $4  output directory
#   Optional $5 activated factor name  $6 normal factor name  $7 top(50)  $8 k(3)
#
# [Output]
#   FPKM.csv
#   signature_genes_not_matched.csv            unmatched signature genes (mostly alias problems)
#   signature_component_fraction_per_sample.csv
#   sample_cluster_k<k>.csv
#   heatmap_top<top>_stroma_genes_log2FPKM.pdf
#
# [Steps]  (the 5 steps ZG wrote in email)
#   Step 1  remove rows without a gene name
#   Step 2  counts → FPKM (fragments per kilobase per million)
#   Step 3  take signature genes
#   Step 4  FPKM x weight matrix = factor score of each sample
#   Step 5  normalize to proportions per sample
#   Step 6  top 50 weighted genes of each stroma type → log2 FPKM heatmap + Ward clustering (requested by James Ban)
#
# [Caution]  Aliases cause lost matches (e.g. LHFPL6 and LHFP); check the unmatched list.
#   The log2 pseudocount of 1 is my choice (not in the original records).
#
# [Usage]
#   Rscript 03_stroma_signature_score_heatmap.R counts.csv gene_length.csv signature.csv out
#
# [Source] email exchange 2020-07-29 to 31, 2020-09-05
#   (original_recovered/10_*/d_*/2020-07_Austin_stroma_top50_genes_heatmap_cutree.txt)
# =============================================================================


suppressPackageStartupMessages(library(pheatmap))


# Step 0 · Parameters ----------------------------------------------------------

a <- commandArgs(TRUE)
cnt <- read.csv(a[1], row.names = NULL, check.names = FALSE, stringsAsFactors = FALSE)
len <- read.csv(a[2], stringsAsFactors = FALSE)
sig <- read.csv(a[3], stringsAsFactors = FALSE)
out <- a[4]
act <- if (length(a) >= 5) a[5] else "Activated stroma"
nor <- if (length(a) >= 6) a[6] else "Normal stroma"
top <- if (length(a) >= 7) as.integer(a[7]) else 50
k <- if (length(a) >= 8) as.integer(a[8]) else 3
dir.create(out, showWarnings = FALSE, recursive = TRUE)


# Step 1 · Clean gene names ----------------------------------------------------

g <- cnt[[1]]
cnt <- as.matrix(cnt[, -1])
keep <- !is.na(g) & trimws(g) != ""
cnt <- rowsum(cnt[keep, , drop = FALSE], g[keep])          # Sum counts of duplicated gene names


# Step 2 · FPKM ----------------------------------------------------------------

L <- len$length_bp[match(rownames(cnt), len$gene)]
cnt <- cnt[!is.na(L), , drop = FALSE]                      # Drop genes without a known length
L <- L[!is.na(L)]
fpkm <- t(t(cnt / (L / 1e3)) / (colSums(cnt) / 1e6))       # Divide by gene length (kb) first, then by sample total (millions)
write.csv(fpkm, file.path(out, "FPKM.csv"))


# Step 3 · Signature weight matrix ---------------------------------------------

W <- xtabs(weight ~ gene + factor, data = sig)             # Long table → gene x factor
W <- unclass(W)
miss <- setdiff(rownames(W), rownames(fpkm))
write.csv(data.frame(signature_gene_not_in_data = miss), file.path(out, "signature_genes_not_matched.csv"), row.names = FALSE)
message(sprintf("signature genes: %d, matched: %d, unmatched (check aliases): %d", nrow(W), nrow(W) - length(miss), length(miss)))
cg <- intersect(rownames(W), rownames(fpkm))


# Steps 4-5 · Score and convert to proportions ---------------------------------

S <- t(fpkm[cg, , drop = FALSE]) %*% W[cg, , drop = FALSE]     # Sample x factor
P <- S / rowSums(S)                                            # Proportions of all factors in a sample sum to 1
write.csv(round(P, 4), file.path(out, "signature_component_fraction_per_sample.csv"))


# Step 6 · Heatmap and clustering ----------------------------------------------

# The top highest-weighted genes of a factor
pick <- function(f) {
  w <- sig[sig$factor == f & sig$gene %in% rownames(fpkm), ]
  head(w$gene[order(-w$weight)], top)
}
ga <- pick(act)
gn <- pick(nor)
gs <- unique(c(ga, gn))
message(sprintf("top genes: %d activated + %d normal = %d unique", length(ga), length(gn), length(gs)))

lg <- log2(fpkm[gs, , drop = FALSE] + 1)
hc <- hclust(dist(t(lg), method = "euclidean"), method = "ward.D2")    # Sample clustering
cls <- cutree(hc, k = k)
write.csv(data.frame(sample = names(cls), cluster = cls), file.path(out, paste0("sample_cluster_k", k, ".csv")), row.names = FALSE)

# Row annotation: which signature a gene belongs to; column annotation: which cluster a sample belongs to
ann_r <- data.frame(row.names = gs, signature = ifelse(gs %in% ga & gs %in% gn, "both", ifelse(gs %in% ga, act, nor)))
ann_c <- data.frame(row.names = names(cls), cluster = factor(cls))
pheatmap(lg, scale = "row", cluster_cols = hc, annotation_row = ann_r, annotation_col = ann_c, cutree_cols = k,
         fontsize_col = 4, fontsize_row = 4, width = max(10, ncol(lg) / 6), height = 12,
         filename = file.path(out, paste0("heatmap_top", top, "_stroma_genes_log2FPKM.pdf")))
print(table(cluster = cls))
