#!/usr/bin/env Rscript
# ATAC x RNA concordance and treatment-vs-treatment log2FC correlation (Moro/Malek IL-2 Treg project, 2020-2021).
# Evidence: Moro et al. EXPERIMENTAL PROCEDURES (2020-10-22):
#   "we cross-classified genes into four categories defined by increased (or decreased) in chromatin accessibility and up- (or
#    down-) regulation in gene expression as compared to PBS control samples ... peaks with significant differential accessibility
#    with >= [1.5X] fold changes and p-value < 0.05, and genes with significant differential expression of >= [2] fold changes and
#    FDR <= 0.01." ; "we computed Spearman correlations between estimated effect sizes (log2 fold changes) for differential
#    expressions of mIL-2/CD25 and mIL-2 samples (when compared to PBS samples)" (strength bands .00-.19 very weak ... .80-1.0 very strong).
#   Cut-offs re-confirmed by A. Moro 2021-04-22 (RNA: FC>=2 & FDR<0.01 for IPA, FC>=1.5 & FDR<0.01 for overlaps; ATAC: FC>=1.5 & P<0.05);
#   reviewer wording: "more accessible / less accessible" rather than "opening / closing".
# Reconstruction choice (NOT recorded): a gene with several significant peaks takes the direction of its peak with the smallest
# p-value; genes whose significant peaks disagree in direction are counted and listed separately. The Fisher test of the 2x2
# concordance table is my addition (not in the Methods).
# Usage: Rscript 04_... <atac_DA.csv: gene,log2FoldChange,pvalue> <rna_DE.csv: gene_name,log2FoldChange,padj> <out_dir>
#        [rna_DE_2nd_treatment.csv for the Spearman comparison]
a <- commandArgs(TRUE)
at <- read.csv(a[1], stringsAsFactors = FALSE); rn <- read.csv(a[2], stringsAsFactors = FALSE); out <- a[3]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
lab <- function(x) ifelse(abs(x) < .2, "very weak", ifelse(abs(x) < .4, "weak", ifelse(abs(x) < .6, "moderate", ifelse(abs(x) < .8, "strong", "very strong"))))
sa <- at[!is.na(at$pvalue) & at$pvalue < 0.05 & abs(at$log2FoldChange) >= log2(1.5) & !is.na(at$gene) & at$gene != "", ]
mixed <- names(which(tapply(sign(sa$log2FoldChange), sa$gene, function(s) length(unique(s)) > 1)))
sa <- sa[order(sa$pvalue), ]; sa <- sa[!duplicated(sa$gene), ]
sa$ATAC <- ifelse(sa$log2FoldChange > 0, "more_accessible", "less_accessible")
sr <- rn[!is.na(rn$padj) & rn$padj <= 0.01 & abs(rn$log2FoldChange) >= 1, ]
sr$RNA <- ifelse(sr$log2FoldChange > 0, "up", "down")
m <- merge(sa[, c("gene", "log2FoldChange", "pvalue", "ATAC")], sr[, c("gene_name", "log2FoldChange", "padj", "RNA")],
           by.x = "gene", by.y = "gene_name", suffixes = c(".ATAC", ".RNA"))
m$mixed_ATAC_direction <- m$gene %in% mixed
m$category <- paste(m$ATAC, m$RNA, sep = "__")
tab <- table(factor(m$ATAC, c("more_accessible", "less_accessible")), factor(m$RNA, c("up", "down")))
print(tab); ft <- fisher.test(tab); message(sprintf("concordance odds ratio %.2f, Fisher p = %.3g", ft$estimate, ft$p.value))
write.csv(m[order(m$category, m$padj), ], file.path(out, "ATAC_x_RNA_four_categories.csv"), row.names = FALSE)
write.csv(as.data.frame.matrix(tab), file.path(out, "ATAC_x_RNA_2x2_counts.csv"))
write.csv(data.frame(n_sig_ATAC_genes = nrow(sa), n_sig_RNA_genes = nrow(sr), n_both = nrow(m), n_mixed_ATAC_direction = length(mixed),
                     fisher_OR = unname(ft$estimate), fisher_p = ft$p.value), file.path(out, "integration_summary.csv"), row.names = FALSE)
if (length(a) >= 4) {                                     # Spearman between two treatments' log2FC vs the same control
  r2 <- read.csv(a[4], stringsAsFactors = FALSE)
  j <- merge(rn[, c("gene_name", "log2FoldChange")], r2[, c("gene_name", "log2FoldChange")], by = "gene_name", suffixes = c(".t1", ".t2"))
  j <- j[complete.cases(j), ]
  ct <- suppressWarnings(cor.test(j$log2FoldChange.t1, j$log2FoldChange.t2, method = "spearman"))
  message(sprintf("Spearman rho = %.3f (%s), n = %d genes, p = %.3g", ct$estimate, lab(ct$estimate), nrow(j), ct$p.value))
  pdf(file.path(out, "log2FC_treatment1_vs_treatment2.pdf")); smoothScatter(j$log2FoldChange.t1, j$log2FoldChange.t2,
      xlab = "log2FC treatment 1 vs control", ylab = "log2FC treatment 2 vs control", main = sprintf("Spearman rho = %.2f", ct$estimate)); abline(0, 1, lty = 2); dev.off()
}
