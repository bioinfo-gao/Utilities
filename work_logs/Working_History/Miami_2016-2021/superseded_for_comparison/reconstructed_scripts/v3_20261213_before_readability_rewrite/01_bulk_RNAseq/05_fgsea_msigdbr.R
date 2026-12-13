#!/usr/bin/env Rscript
# In-R GSEA with fgsea + msigdbr, the variant ZG used for the Moro/Malek IL-2 project (2021).
# Evidence: method paragraph "fsea-and-msigdbr.docx" (ZG): fgsea + msigdbr on all DE results (FP/IL2 treatments) against
#   C2:CGP, C3:TFT:GTRD, C3:TFT:TFT_Legacy, C7; Lily Wang 2021-04-22: "Use t-statistics to rank; gene sets TFT:GTRD, C2:CP,
#   IMMUNESIGDB". Ranking statistic = DESeq2 Wald stat (as in the .rnk files of 02_deseq2_two_group.R).
# NOT preserved: nperm/minSize/maxSize, the plotting code. Defaults below are fgsea's (reconstruction).
# Usage: Rscript 05_fgsea_msigdbr.R <DE.csv with gene_name,stat> <out_dir> [species="Mus musculus"] [sets="C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7"]
suppressPackageStartupMessages({library(fgsea); library(msigdbr); library(ggplot2)})
a <- commandArgs(TRUE)
de <- read.csv(a[1], stringsAsFactors = FALSE); out <- a[2]; dir.create(out, showWarnings = FALSE, recursive = TRUE)
species <- if (length(a) >= 3) a[3] else "Mus musculus"
sets <- strsplit(if (length(a) >= 4) a[4] else "C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7", ",")[[1]]
de <- de[!is.na(de$stat) & !is.na(de$gene_name) & de$gene_name != "", ]
de <- de[order(-abs(de$stat)), ]; de <- de[!duplicated(de$gene_name), ]          # one value per symbol: keep largest |stat|
ranks <- setNames(de$stat, de$gene_name)
get_sets <- function(spec) {                                                       # msigdbr >= 10 uses collection/subcollection
  p <- strsplit(spec, ":")[[1]]; cat <- p[1]; sub <- if (length(p) > 1) paste(p[-1], collapse = ":") else NULL
  if ("collection" %in% names(formals(msigdbr))) msigdbr(species = species, collection = cat, subcollection = sub)
  else msigdbr(species = species, category = cat, subcategory = sub)
}
summ <- list()
for (s in sets) {
  m <- get_sets(s); pw <- split(m$gene_symbol, m$gs_name)
  set.seed(1)
  r <- fgsea(pathways = pw, stats = ranks, minSize = 15, maxSize = 500)
  r <- r[order(r$padj), ]; r$leadingEdge <- vapply(r$leadingEdge, paste, "", collapse = ";")
  tag <- gsub("[:]", "_", s)
  write.csv(as.data.frame(r), file.path(out, paste0("fgsea_", tag, ".csv")), row.names = FALSE)
  top <- head(r[r$padj < 0.25, ], 20)
  if (nrow(top) > 0) {
    g <- ggplot(top, aes(reorder(pathway, NES), NES, fill = NES > 0)) + geom_col() + coord_flip() +
      labs(x = NULL, title = paste(s, "- top pathways, FDR < 0.25")) + theme_bw() + guides(fill = "none")
    ggsave(file.path(out, paste0("fgsea_", tag, "_top.pdf")), g, width = 9, height = 6)
    pdf(file.path(out, paste0("fgsea_", tag, "_enrichment_top1.pdf"))); print(plotEnrichment(pw[[top$pathway[1]]], ranks) + ggtitle(top$pathway[1])); dev.off()
  }
  summ[[s]] <- data.frame(collection = s, n_sets = length(pw), n_FDR_0.25 = sum(r$padj < 0.25, na.rm = TRUE))
}
print(do.call(rbind, summ))
