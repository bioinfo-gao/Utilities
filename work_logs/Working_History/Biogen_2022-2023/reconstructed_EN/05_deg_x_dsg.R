#!/usr/bin/env Rscript
# =============================================================================
# 05_deg_x_dsg.R  --  joint interpretation of differential expression (DEG) and differential splicing (DSG)
# =============================================================================
#
# [Goal]
#   Question: can a gene's expression change be explained by a splicing change?
#   Typical mechanism: inclusion of a poison exon (exon carrying a premature stop codon)
#             → NMD (nonsense-mediated decay) → lower mRNA.
#
# [Position in the workflow]
#   Expression analysis (16 → 17, or QuickOmics export) ──┐
#                                             ├→ [05 this script]
#   Wide table of 03_dsg_gene_summary.R ──────────────────┘
#
# [Input]
#   --deg    long DEG table, columns Gene.Name, test, logFC, P.Value, Adj.P.Value (one row per gene per comparison;
#            QuickOmics/limma export, or DESeq2 results renamed to these columns)
#   --dsg    summarytable_minpadj_maxPdPSI_dPSI_*.csv (output of 03)
#   --map    two-column tsv: deg_test <TAB> dsg_comparison (the two systems name comparisons differently; map by hand)
#   --genes  optional genes of interest, comma-separated (e.g. HTT,MSH3,FOXM1)
#
# [Output] --out_dir
#   DEG_x_DSG_all_comparisons.csv   one row per gene per comparison, with class
#   DEG_x_DSG_counts.csv            genes per class per comparison
#   genes_of_interest.csv           genes of interest (only with --genes)
#   DSG_dPSI_vs_logFC.pdf           splicing effect size of DSGs vs expression change
#
# [Steps]
#   Step 0  load packages, read arguments
#   Step 1  read three tables
#   Step 2  per comparison: merge DEG and DSG by gene and classify
#   Step 3  write tables
#   Step 4  plot
#
# [Classification]
#   is_DEG         Adj.P.Value < 0.05 and |logFC| >= 1 (change with --fdr, --lfc)
#   is_DSG         has a dPSI value in the wide table of 03
#   NMD_candidate  DSG with decreased expression (logFC < 0, Adj.P < 0.05; |logFC| >= 1 not required)
#
# [Usage]
#   Rscript 05_deg_x_dsg.R --deg deg_long.tsv --dsg dsg/summarytable_*.csv \
#           --map deg2dsg.tsv --genes HTT,MSH3,FOXM1 --out_dir dx
#
# [Source] tmp_DEG_DSG.R (HTT/MSH3/FOXM1 query, 2023-08), quickOmics.R (TST12188 DEG reanalysis, 2023-09)
# =============================================================================


# Step 0 · Load packages, read command-line arguments --------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling and plotting
  library(data.table)   # fread / fwrite
})

# Parse --key value / --key=value. Arguments with NA default are required
parse_cli <- function(defaults) {
  a <- commandArgs(TRUE)
  o <- defaults
  i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i])
    v <- NA
    if (grepl("=", k)) {
      v <- sub("^[^=]*=", "", k)
      k <- sub("=.*$", "", k)
    } else {
      v <- a[i + 1]
      i <- i + 1
    }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v
    i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}

o <- parse_cli(list(
  deg     = NA_character_,
  dsg     = NA_character_,
  map     = NA_character_,
  genes   = "",
  out_dir = NA_character_,
  fdr     = 0.05,
  lfc     = 1               # log2 scale, i.e. 2-fold
))
dir.create(o$out_dir, recursive = TRUE, showWarnings = FALSE)


# Step 1 · Read ----------------------------------------------------------------

deg <- fread(o$deg)
dsg <- fread(o$dsg)
mp <- fread(o$map, header = FALSE, col.names = c("deg_test", "dsg_comparison"))
goi <- if (nzchar(o$genes)) strsplit(o$genes, ",")[[1]] else character()    # goi = genes of interest


# Step 2 · Merge and classify per comparison -----------------------------------
# Process each row of mp once; stack the results

all <- pmap_dfr(mp, function(deg_test, dsg_comparison) {

  # Expression results of this comparison
  d <- deg %>% filter(test == deg_test) %>% select(Gene.Name, logFC, P.Value, Adj.P.Value)

  # Splicing column of this comparison (named dPSI_<comparison>); strip suffix and keep DSGs only
  s <- dsg %>%
    select(geneSymbol, ends_with(paste0("_", dsg_comparison))) %>%
    rename_with(~ sub(paste0("_", dsg_comparison, "$"), "", .x)) %>%
    filter(!is.na(dPSI))

  # full_join: keep genes present on either side
  full_join(d, s, by = c("Gene.Name" = "geneSymbol")) %>%
    mutate(comparison = dsg_comparison,
           is_DEG = !is.na(Adj.P.Value) & Adj.P.Value < o$fdr & abs(logFC) >= o$lfc,
           is_DSG = !is.na(dPSI),
           class = case_when(is_DEG & is_DSG ~ "DEG+DSG",
                             is_DEG          ~ "DEG only",
                             is_DSG          ~ "DSG only",
                             TRUE            ~ "neither"),
           NMD_candidate = is_DSG & !is.na(logFC) & logFC < 0 & Adj.P.Value < o$fdr)
})


# Step 3 · Write tables --------------------------------------------------------

fwrite(all, file.path(o$out_dir, "DEG_x_DSG_all_comparisons.csv"))

summ <- all %>% count(comparison, class) %>% pivot_wider(names_from = class, values_from = n, values_fill = 0)
fwrite(summ, file.path(o$out_dir, "DEG_x_DSG_counts.csv"))
print(summ)

if (length(goi)) fwrite(all %>% filter(Gene.Name %in% goi), file.path(o$out_dir, "genes_of_interest.csv"))


# Step 4 · Plots ---------------------------------------------------------------
# Plot DSGs only: x = splicing change, y = expression change; below the 0 line = spliced differently and down

p <- ggplot(all %>% filter(is_DSG, !is.na(logFC)), aes(dPSI, logFC, colour = is_DEG)) +
  geom_point(alpha = 0.6) +
  facet_wrap(~ comparison) +
  geom_hline(yintercept = 0, linetype = 2) +
  labs(x = "|dPSI| (gene level)", y = "log2 fold change", title = "Expression change of differentially spliced genes") +
  theme_bw()
ggsave(file.path(o$out_dir, "DSG_dPSI_vs_logFC.pdf"), p, width = 12, height = 9)
