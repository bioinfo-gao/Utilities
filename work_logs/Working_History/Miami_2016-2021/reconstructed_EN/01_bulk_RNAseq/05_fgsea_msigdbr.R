#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 05  --  GSEA inside R (fgsea + msigdbr)
# =============================================================================
#
# [Goal]  Enrichment version used for the Moro/Malek IL-2 project (2021)
#
# [Position in the workflow]
#   Result CSV from 02_deseq2_two_group.R → [05 this script]
#   Alternative to 03_gsea_preranked.sh
#
# [Input]
#   $1  DE.csv with gene_name, stat (DESeq2 Wald statistic)
#   $2  output directory
#   $3  species, default "Mus musculus"
#   $4  gene-set collections, comma-separated, default C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7
#
# [Output]  per collection: fgsea_<collection>.csv, _top.pdf (top 20 at FDR<0.25), _enrichment_top1.pdf
#
# [Steps]
#   Step 1  read DE table, build ranking vector
#   Step 2  function get_sets(): fetch gene sets from msigdbr
#   Step 3  per collection: fgsea → write table → plot
#
# [What is backed by original records]
#   Choice of gene sets and "rank by t statistic" come from ZG's method paragraph fsea-and-msigdbr.docx and
#   Lily Wang's comments of 2021-04-22. Not preserved: nperm / minSize / maxSize and the plotting code;
#   fgsea defaults are used here (reconstructed).
#
# [Usage]
#   Rscript 05_fgsea_msigdbr.R <DE.csv> <out_dir> [species] [sets]
# =============================================================================


suppressPackageStartupMessages({
  library(fgsea)       # Fast GSEA
  library(msigdbr)     # MSigDB gene sets
  library(ggplot2)
})


# Step 1 · Arguments and ranking vector ----------------------------------------

a <- commandArgs(TRUE)
de <- read.csv(a[1], stringsAsFactors = FALSE)
out <- a[2]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
species <- if (length(a) >= 3) a[3] else "Mus musculus"
sets <- strsplit(if (length(a) >= 4) a[4] else "C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7", ",")[[1]]

de <- de[!is.na(de$stat) & !is.na(de$gene_name) & de$gene_name != "", ]
de <- de[order(-abs(de$stat)), ]
de <- de[!duplicated(de$gene_name), ]                  # For duplicated gene names keep the one with the largest |stat|
ranks <- setNames(de$stat, de$gene_name)


# Step 2 · Fetch gene sets -----------------------------------------------------
# spec looks like "C2:CP" or "C3:TFT:GTRD"; argument names changed in msigdbr 10, both supported

get_sets <- function(spec) {
  p <- strsplit(spec, ":")[[1]]
  cat <- p[1]
  sub <- if (length(p) > 1) paste(p[-1], collapse = ":") else NULL
  if ("collection" %in% names(formals(msigdbr))) msigdbr(species = species, collection = cat, subcollection = sub)
  else msigdbr(species = species, category = cat, subcategory = sub)
}


# Step 3 · Per collection ------------------------------------------------------

summ <- list()
for (s in sets) {
  m <- get_sets(s)
  pw <- split(m$gene_symbol, m$gs_name)                # Pathway name → gene list

  set.seed(1)                                          # fgsea uses random sampling
  r <- fgsea(pathways = pw, stats = ranks, minSize = 15, maxSize = 500)
  r <- r[order(r$padj), ]
  r$leadingEdge <- vapply(r$leadingEdge, paste, "", collapse = ";")    # List columns must become strings before writing CSV

  tag <- gsub("[:]", "_", s)                           # Colons are not allowed in file names
  write.csv(as.data.frame(r), file.path(out, paste0("fgsea_", tag, ".csv")), row.names = FALSE)

  top <- head(r[r$padj < 0.25, ], 20)
  if (nrow(top) > 0) {
    # NES bar plot
    g <- ggplot(top, aes(reorder(pathway, NES), NES, fill = NES > 0)) +
      geom_col() +
      coord_flip() +
      labs(x = NULL, title = paste(s, "- top pathways, FDR < 0.25")) +
      theme_bw() +
      guides(fill = "none")
    ggsave(file.path(out, paste0("fgsea_", tag, "_top.pdf")), g, width = 9, height = 6)
    # Enrichment curve of the top pathway
    pdf(file.path(out, paste0("fgsea_", tag, "_enrichment_top1.pdf")))
    print(plotEnrichment(pw[[top$pathway[1]]], ranks) + ggtitle(top$pathway[1]))
    dev.off()
  }
  summ[[s]] <- data.frame(collection = s, n_sets = length(pw), n_FDR_0.25 = sum(r$padj < 0.25, na.rm = TRUE))
}
print(do.call(rbind, summ))                            # Number tested and number significant per collection
