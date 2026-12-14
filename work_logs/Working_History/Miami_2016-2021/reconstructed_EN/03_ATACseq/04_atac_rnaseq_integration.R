#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 04  --  do accessibility changes agree with expression changes
# =============================================================================
#
# [Goal]
#   Moro/Malek IL-2 Treg project (2020-2021):
#   (1) genes in four classes, "more / less accessible" x "up / down" (all versus PBS control)
#   (2) how similar the log2FC of the two treatments are (Spearman)
#
# [Position in the workflow]
#   DA results from 02 (organized by gene) + RNA-seq DE results → [04 this script]
#
# [Input]
#   $1  atac_DA.csv   gene, log2FoldChange, pvalue
#   $2  rna_DE.csv    gene_name, log2FoldChange, padj
#   $3  output directory
#   $4  optional rna_DE.csv of the second treatment (for Spearman)
#
# [Output]
#   ATAC_x_RNA_four_categories.csv, ATAC_x_RNA_2x2_counts.csv,
#   integration_summary.csv, log2FC_treatment1_vs_treatment2.pdf (when $4 is given)
#
# [Steps]
#   Step 1  read tables
#   Step 2  select significant ATAC peaks (one row per gene) and significant DE genes
#   Step 3  merge into four classes, Fisher test
#   Step 4  optional: Spearman between the two treatments
#
# [Thresholds]  (from the paper methods, reconfirmed by A. Moro 2021-04-22)
#   ATAC  fold >= 1.5 and P < 0.05
#   RNA   fold >= 2   and FDR <= 0.01
#   Wording requested by reviewers: "more accessible / less accessible", not "opening / closing"
#
# [My own choices]  With several significant peaks per gene, take the direction of the lowest-p peak; genes with
#   conflicting directions are counted separately; I added the Fisher test of the 2x2 table (not in the original).
#
# [Usage]
#   Rscript 04_atac_rnaseq_integration.R atac_DA.csv rna_DE.csv out [rna_DE_2nd.csv]
# =============================================================================


# Step 1 · Read tables ---------------------------------------------------------

a <- commandArgs(TRUE)
at <- read.csv(a[1], stringsAsFactors = FALSE)
rn <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# Correlation → verbal strength (bins of the paper: .00-.19 very weak ... .80-1.0 very strong)
lab <- function(x) ifelse(abs(x) < .2, "very weak", ifelse(abs(x) < .4, "weak", ifelse(abs(x) < .6, "moderate", ifelse(abs(x) < .8, "strong", "very strong"))))


# Step 2 · Selection -----------------------------------------------------------

# ATAC: significant peaks; record genes with conflicting directions; keep the lowest-p peak per gene
sa <- at[!is.na(at$pvalue) & at$pvalue < 0.05 & abs(at$log2FoldChange) >= log2(1.5) & !is.na(at$gene) & at$gene != "", ]
mixed <- names(which(tapply(sign(sa$log2FoldChange), sa$gene, function(s) length(unique(s)) > 1)))
sa <- sa[order(sa$pvalue), ]
sa <- sa[!duplicated(sa$gene), ]
sa$ATAC <- ifelse(sa$log2FoldChange > 0, "more_accessible", "less_accessible")

# RNA
sr <- rn[!is.na(rn$padj) & rn$padj <= 0.01 & abs(rn$log2FoldChange) >= 1, ]
sr$RNA <- ifelse(sr$log2FoldChange > 0, "up", "down")


# Step 3 · Four classes --------------------------------------------------------

m <- merge(sa[, c("gene", "log2FoldChange", "pvalue", "ATAC")], sr[, c("gene_name", "log2FoldChange", "padj", "RNA")],
           by.x = "gene", by.y = "gene_name", suffixes = c(".ATAC", ".RNA"))
m$mixed_ATAC_direction <- m$gene %in% mixed
m$category <- paste(m$ATAC, m$RNA, sep = "__")

tab <- table(factor(m$ATAC, c("more_accessible", "less_accessible")), factor(m$RNA, c("up", "down")))
print(tab)
ft <- fisher.test(tab)        # Are the two directions associated (odds ratio > 1 = mostly same direction)
message(sprintf("concordance odds ratio %.2f, Fisher p = %.3g", ft$estimate, ft$p.value))

write.csv(m[order(m$category, m$padj), ], file.path(out, "ATAC_x_RNA_four_categories.csv"), row.names = FALSE)
write.csv(as.data.frame.matrix(tab), file.path(out, "ATAC_x_RNA_2x2_counts.csv"))
write.csv(data.frame(n_sig_ATAC_genes = nrow(sa), n_sig_RNA_genes = nrow(sr), n_both = nrow(m), n_mixed_ATAC_direction = length(mixed),
                     fisher_OR = unname(ft$estimate), fisher_p = ft$p.value), file.path(out, "integration_summary.csv"), row.names = FALSE)


# Step 4 · Correlation of expression changes between treatments (optional) -----
# Uses all shared genes (not only significant ones)

if (length(a) >= 4) {
  r2 <- read.csv(a[4], stringsAsFactors = FALSE)
  j <- merge(rn[, c("gene_name", "log2FoldChange")], r2[, c("gene_name", "log2FoldChange")], by = "gene_name", suffixes = c(".t1", ".t2"))
  j <- j[complete.cases(j), ]
  ct <- suppressWarnings(cor.test(j$log2FoldChange.t1, j$log2FoldChange.t2, method = "spearman"))
  message(sprintf("Spearman rho = %.3f (%s), n = %d genes, p = %.3g", ct$estimate, lab(ct$estimate), nrow(j), ct$p.value))
  pdf(file.path(out, "log2FC_treatment1_vs_treatment2.pdf"))
  smoothScatter(j$log2FoldChange.t1, j$log2FoldChange.t2,
      xlab = "log2FC treatment 1 vs control", ylab = "log2FC treatment 2 vs control", main = sprintf("Spearman rho = %.2f", ct$estimate))
  abline(0, 1, lty = 2)       # y = x reference line
  dev.off()
}
