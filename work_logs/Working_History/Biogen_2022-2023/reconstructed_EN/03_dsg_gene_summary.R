#!/usr/bin/env Rscript
# =============================================================================
# 03_dsg_gene_summary.R  --  summarize comparisons into differentially spliced genes (DSG)
# =============================================================================
#
# [Goal]
#   Collapse event-level results (many rows per gene) into "one row per gene per comparison",
#   to compare the extent and overlap of off-target effects across compound x dose x cell line.
#   DSG = differentially spliced gene.
#
# [Position in the workflow]
#   02_make_master_table.R  →  [03 this script]  →  04 3vs3 vs 4vs4 comparison
#                                              →  05 DEG x DSG
#                                              →  08 on-target vs number of DSGs
#                                              →  09 cross-batch consistency, 15 RASL candidates
#
# [Input] filteredevents_<comparison>_*.csv in --in_dir (output of 02, or of the DNAnexus shared pipeline)
#
# [Output] --out_dir; all file names carry the threshold string param
#   summarytable_minpadj_maxPdPSI_dPSI_*.csv   gene x comparison wide table (main downstream input)
#   binary_*.csv                               0/1 matrix: is the gene a DSG in the comparison
#   DSG_counts_*.pdf                           number of DSGs per comparison
#   UpSet_*.pdf                                DSG overlap between comparisons
#   scatter_<comparison>_vs_reference.pdf      |dPSI| scatter against the reference drug (only with --reference_regex)
#
# [Steps]
#   Step 0  load packages, read arguments
#   Step 1  function gene_level(): events → genes
#   Step 2  per comparison: filter by tool thresholds → collapse to genes → build wide table
#   Step 3  derive 0/1 matrix
#   Step 4  plots: DSG counts, UpSet, comparison with reference drug
#
# [Two core rules]
#   Thresholds (stricter than 02 pre-filter)  rMATS |dPSI| >= 0.3; LeafCutter >= 0.25;
#                               MAJIQ uses the rows with Cutoff_dPSI >= 0.3
#   Several events per gene                   take the smallest FDR (MAJIQ: 1 - P(dPSI)); ties: largest |dPSI|;
#                               rMATS/LeafCutter rows take precedence over MAJIQ-only rows
#
# [Usage]
#   Rscript 03_dsg_gene_summary.R --in_dir filt --out_dir dsg --reference_regex REF_CMPD_10x
#
# [Source] rebuilt from Down_stream_step6_plotting.R, plot_tools.R, R_code_raw_12188.R (2023-03 to 10);
#          the collapsing rule is the original function minpdj_maxdPSI_FDR_qual ("09-28 all abs() ZG").
# =============================================================================


# Step 0 · Load packages, read command-line arguments --------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling and ggplot2 plotting
  library(data.table)   # fread / fwrite
  library(UpSetR)       # Multi-set overlap plots
  library(ggrepel)      # Non-overlapping gene labels on scatter plots
})

# Parse --key value / --key=value (no optparse). Arguments with NA default are required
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

opt <- parse_cli(list(
  in_dir  = NA_character_,                  # Required
  out_dir = NA_character_,                  # Required
  pattern = "^filteredevents_.*\\.csv$",    # Which files make up one comparison
  thr_rm  = 0.3,                            # rMATS |dPSI| threshold
  thr_lc  = 0.25,                           # LeafCutter |dPSI| threshold
  thr_mj  = 0.3,                            # MAJIQ cutoff threshold
  # Tool names in the Algorithm column; the 2023 DNAnexus pipeline uses rmats_turbo / majiq_v2, override by argument
  alg_rm  = "rmats",
  alg_lc  = "leafcutter",
  alg_mj  = "majiq",
  reference_regex = ""                      # Column-name regex of the reference drug comparison, e.g. "REF_CMPD_10x_vs_"
))

dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

# Threshold string: put into output file names so the parameters can be seen later
param <- sprintf("dPSIrm%s_dPSIlc%s_padj0.05_EdPSI%s_PdPSI0.9_M50", opt$thr_rm, opt$thr_lc, opt$thr_mj)


# Step 1 · Events → genes ------------------------------------------------------
# Input: event table of one comparison; returns one row per gene: geneSymbol, FDR_equal, dPSI, Algorithm

gene_level <- function(tb) {
  tb %>%
    filter(geneSymbol != ".", !is.na(geneSymbol)) %>%              # Remove events without gene annotation
    mutate(score = ifelse(Algorithm == opt$alg_mj, 1 - PdPSI, FDR),  # Unify to "smaller = more reliable"
           absd = abs(dPSI)) %>%
    group_by(geneSymbol) %>%
    # Sort keys: (1) rows with FDR first (rMATS/LeafCutter preferred) (2) small score (3) large |dPSI|
    arrange(is.na(FDR), score, desc(absd), .by_group = TRUE) %>%
    slice(1) %>%                                                   # Keep the first row per gene
    ungroup() %>%
    transmute(geneSymbol, FDR_equal = score, dPSI = absd, Algorithm)   # dPSI is absolute from here on
}


# Step 2 · Filter each comparison and build the wide table ---------------------

files <- list.files(opt$in_dir, pattern = opt$pattern)
stopifnot(length(files) > 0)
# Comparison name from the file name: strip the "filteredevents_" prefix and "_dPSI0.1_..." suffix
short <- sub("_dPSI0\\.1_.*$", "", sub("^filteredevents_", "", files))

per <- map2(files, short, function(f, s) {
  tb <- fread(file.path(opt$in_dir, f))
  if (!"Cutoff_dPSI" %in% names(tb)) tb$Cutoff_dPSI <- NA_real_    # Add empty columns when there is no MAJIQ

  t2 <- tb %>% filter((Algorithm == opt$alg_rm & abs(dPSI) >= opt$thr_rm) |
                      (Algorithm == opt$alg_lc & abs(dPSI) >= opt$thr_lc) |
                      (Algorithm == opt$alg_mj & Cutoff_dPSI >= opt$thr_mj))

  # Print event and gene numbers before and after filtering for checking
  message(sprintf("%-55s events in %6d  pass %6d  genes %5d", s, nrow(tb), nrow(t2), n_distinct(t2$geneSymbol)))

  gene_level(t2) %>% rename_with(~ paste0(.x, "_", s), -geneSymbol)    # Add the comparison suffix to column names
})

wide <- reduce(per, full_join, by = "geneSymbol")   # Keep genes that appear in any comparison
fwrite(wide, file.path(opt$out_dir, paste0("summarytable_minpadj_maxPdPSI_dPSI_", param, ".csv")))


# Step 3 · 0/1 matrix ----------------------------------------------------------
# Rows = genes, columns = comparisons; 1 if there is a dPSI value (passed threshold)

dpsi <- wide %>% select(geneSymbol, starts_with("dPSI_")) %>% column_to_rownames("geneSymbol")
colnames(dpsi) <- sub("^dPSI_", "", colnames(dpsi))
bin <- (!is.na(as.matrix(dpsi))) * 1L
fwrite(as.data.frame(bin) %>% rownames_to_column("gene"), file.path(opt$out_dir, paste0("binary_", param, ".csv")))


# Step 4 · Plots ---------------------------------------------------------------

## 4a. Number of DSGs per comparison (horizontal bars sorted by count)
cnt <- tibble(comparison = colnames(bin), nDSG = colSums(bin)) %>%
  mutate(comparison = fct_reorder(comparison, nDSG))
g <- ggplot(cnt, aes(comparison, nDSG)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() +
  labs(x = NULL, y = "Number of differentially spliced genes", title = param) +
  theme_bw()
ggsave(file.path(opt$out_dir, paste0("DSG_counts_", param, ".pdf")), g, width = 8, height = 0.25 * nrow(cnt) + 2)

## 4b. Overlap of off-target genes between comparisons (needs at least two)
if (ncol(bin) >= 2) {
  pdf(file.path(opt$out_dir, paste0("UpSet_", param, ".pdf")), width = 12, height = 7, onefile = FALSE)
  print(upset(as.data.frame(bin), nsets = min(ncol(bin), 40), order.by = "freq", nintersects = 40))
  dev.off()
}

## 4c. Each comparison vs the reference drug (e.g. internal compound vs risdiplam at the same dose multiple)
## x = |dPSI| of reference, y = |dPSI| of this comparison; 0 where not a DSG
if (nzchar(opt$reference_regex)) {
  ref_col <- grep(opt$reference_regex, colnames(dpsi), value = TRUE)[1]   # If several match, take the first
  for (cc in setdiff(colnames(dpsi), ref_col)) {
    d <- tibble(gene = rownames(dpsi), x = dpsi[[ref_col]], y = dpsi[[cc]]) %>%
      filter(!(is.na(x) & is.na(y))) %>%                                  # Genes that are DSG in neither are not plotted
      mutate(across(c(x, y), ~ replace_na(.x, 0)))
    p <- ggplot(d, aes(x, y)) +
      geom_abline(linetype = 2, colour = "grey60") +                      # y = x diagonal
      geom_point(alpha = 0.6) +
      geom_text_repel(aes(label = gene), size = 2.5, max.overlaps = 30) +
      labs(x = paste0("|dPSI| ", ref_col), y = paste0("|dPSI| ", cc), title = "Gene-level |dPSI| (0 = not a DSG)") +
      theme_bw()
    ggsave(file.path(opt$out_dir, paste0("scatter_", cc, "_vs_reference.pdf")), p, width = 7, height = 6)
  }
}
