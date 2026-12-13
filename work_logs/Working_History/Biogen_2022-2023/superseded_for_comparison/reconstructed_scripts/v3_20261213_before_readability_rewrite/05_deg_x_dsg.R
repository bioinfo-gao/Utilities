#!/usr/bin/env Rscript
# Join differential expression (DEG) with gene-level differential splicing (DSG) for each comparison.
# Reconstructed from tmp_DEG_DSG.R (HTT/MSH3/FOXM1 look-ups, 2023-08) and quickOmics.R (TST12188 DEG re-analysis, 2023-09).
# Question answered: is a gene's expression change explained by a splicing change (e.g. poison exon -> NMD -> lower mRNA)?
# Inputs : --deg   long DEG table with columns Gene.Name, test, logFC, P.Value, Adj.P.Value (QuickOmics/limma export,
#                  or DESeq2 results renamed to these columns), one row per gene per test
#          --dsg   summarytable_minpadj_maxPdPSI_dPSI_*.csv from 03_dsg_gene_summary.R
#          --map   2-column tsv: deg_test <TAB> dsg_comparison   (names differ between the two systems)
#          --genes optional comma list of genes of interest (e.g. HTT,MSH3,FOXM1)
suppressPackageStartupMessages({library(tidyverse); library(data.table)})
parse_cli <- function(defaults) {   # minimal --key value / --key=value parser (no optparse dependency)
  a <- commandArgs(TRUE); o <- defaults; i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i]); v <- NA
    if (grepl("=", k)) { v <- sub("^[^=]*=", "", k); k <- sub("=.*$", "", k) } else { v <- a[i + 1]; i <- i + 1 }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v; i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}
o <- parse_cli(list(deg = NA_character_, dsg = NA_character_, map = NA_character_, genes = "",
                   out_dir = NA_character_, fdr = 0.05, lfc = 1))
dir.create(o$out_dir, recursive = TRUE, showWarnings = FALSE)
deg <- fread(o$deg); dsg <- fread(o$dsg); mp <- fread(o$map, header = FALSE, col.names = c("deg_test", "dsg_comparison"))
goi <- if (nzchar(o$genes)) strsplit(o$genes, ",")[[1]] else character()
all <- pmap_dfr(mp, function(deg_test, dsg_comparison) {
  d <- deg %>% filter(test == deg_test) %>% select(Gene.Name, logFC, P.Value, Adj.P.Value)
  s <- dsg %>% select(geneSymbol, ends_with(paste0("_", dsg_comparison))) %>%
    rename_with(~ sub(paste0("_", dsg_comparison, "$"), "", .x)) %>% filter(!is.na(dPSI))
  full_join(d, s, by = c("Gene.Name" = "geneSymbol")) %>%
    mutate(comparison = dsg_comparison,
           is_DEG = !is.na(Adj.P.Value) & Adj.P.Value < o$fdr & abs(logFC) >= o$lfc,
           is_DSG = !is.na(dPSI),
           class = case_when(is_DEG & is_DSG ~ "DEG+DSG", is_DEG ~ "DEG only", is_DSG ~ "DSG only", TRUE ~ "neither"),
           NMD_candidate = is_DSG & !is.na(logFC) & logFC < 0 & Adj.P.Value < o$fdr)
})
fwrite(all, file.path(o$out_dir, "DEG_x_DSG_all_comparisons.csv"))
summ <- all %>% count(comparison, class) %>% pivot_wider(names_from = class, values_from = n, values_fill = 0)
fwrite(summ, file.path(o$out_dir, "DEG_x_DSG_counts.csv")); print(summ)
if (length(goi)) fwrite(all %>% filter(Gene.Name %in% goi), file.path(o$out_dir, "genes_of_interest.csv"))
p <- ggplot(all %>% filter(is_DSG, !is.na(logFC)), aes(dPSI, logFC, colour = is_DEG)) + geom_point(alpha = 0.6) +
  facet_wrap(~ comparison) + geom_hline(yintercept = 0, linetype = 2) +
  labs(x = "|dPSI| (gene level)", y = "log2 fold change", title = "Expression change of differentially spliced genes") + theme_bw()
ggsave(file.path(o$out_dir, "DSG_dPSI_vs_logFC.pdf"), p, width = 12, height = 9)
