#!/usr/bin/env Rscript
# Gene-level differential-splicing (DSG) summary across many comparisons (compounds x doses x cell lines).
# Reconstructed from Down_stream_step6_plotting.R, plot_tools.R, R_code_raw_12188.R (2023-03..10).
#  1) per comparison, keep events passing algorithm-specific |dPSI| thresholds (rMATS 0.3, LeafCutter 0.25, MAJIQ 0.3)
#  2) collapse to one row per gene: min FDR (rMATS/LeafCutter) or max P(dPSI) (MAJIQ, reported as 1-P), max |dPSI| on ties,
#     and which algorithm supplied it   (function minpdj_maxdPSI_FDR_qual, "09-28 all abs() ZG")
#  3) wide gene x comparison table + binary DSG matrix -> DSG counts, UpSet, compound-vs-reference dPSI scatter
# Input: filteredevents_<comparison>_*.csv from 02_make_master_table.R (or the DNAnexus master pipeline).
suppressPackageStartupMessages({library(tidyverse); library(data.table); library(UpSetR); library(ggrepel)})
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
opt <- parse_cli(list(in_dir = NA_character_, out_dir = NA_character_,
  pattern = "^filteredevents_.*\\.csv$",
  thr_rm = 0.3, thr_lc = 0.25, thr_mj = 0.3,
  alg_rm = "rmats", alg_lc = "leafcutter", alg_mj = "majiq",   # 2023 DNAnexus pipeline: rmats_turbo / leafcutter / majiq_v2
  reference_regex = ""))                                       # e.g. "REF_CMPD_10x_vs_": x axis of the compound-vs-reference scatter
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)
param <- sprintf("dPSIrm%s_dPSIlc%s_padj0.05_EdPSI%s_PdPSI0.9_M50", opt$thr_rm, opt$thr_lc, opt$thr_mj)

gene_level <- function(tb) {
  tb %>% filter(geneSymbol != ".", !is.na(geneSymbol)) %>%
    mutate(score = ifelse(Algorithm == opt$alg_mj, 1 - PdPSI, FDR), absd = abs(dPSI)) %>%
    group_by(geneSymbol) %>%
    # rMATS/LeafCutter rows win on min FDR; a gene supported only by MAJIQ falls back to max P(dPSI)
    arrange(is.na(FDR), score, desc(absd), .by_group = TRUE) %>% slice(1) %>% ungroup() %>%
    transmute(geneSymbol, FDR_equal = score, dPSI = absd, Algorithm)
}

files <- list.files(opt$in_dir, pattern = opt$pattern)
stopifnot(length(files) > 0)
short <- sub("_dPSI0\\.1_.*$", "", sub("^filteredevents_", "", files))
per <- map2(files, short, function(f, s) {
  tb <- fread(file.path(opt$in_dir, f))
  if (!"Cutoff_dPSI" %in% names(tb)) tb$Cutoff_dPSI <- NA_real_
  t2 <- tb %>% filter((Algorithm == opt$alg_rm & abs(dPSI) >= opt$thr_rm) |
                      (Algorithm == opt$alg_lc & abs(dPSI) >= opt$thr_lc) |
                      (Algorithm == opt$alg_mj & Cutoff_dPSI >= opt$thr_mj))
  message(sprintf("%-55s events in %6d  pass %6d  genes %5d", s, nrow(tb), nrow(t2), n_distinct(t2$geneSymbol)))
  gene_level(t2) %>% rename_with(~ paste0(.x, "_", s), -geneSymbol)
})
wide <- reduce(per, full_join, by = "geneSymbol")
fwrite(wide, file.path(opt$out_dir, paste0("summarytable_minpadj_maxPdPSI_dPSI_", param, ".csv")))

dpsi <- wide %>% select(geneSymbol, starts_with("dPSI_")) %>% column_to_rownames("geneSymbol")
colnames(dpsi) <- sub("^dPSI_", "", colnames(dpsi))
bin <- (!is.na(as.matrix(dpsi))) * 1L
fwrite(as.data.frame(bin) %>% rownames_to_column("gene"), file.path(opt$out_dir, paste0("binary_", param, ".csv")))

## DSG count per comparison
cnt <- tibble(comparison = colnames(bin), nDSG = colSums(bin)) %>%
  mutate(comparison = fct_reorder(comparison, nDSG))
g <- ggplot(cnt, aes(comparison, nDSG)) + geom_col(fill = "steelblue") + geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() + labs(x = NULL, y = "Number of differentially spliced genes", title = param) + theme_bw()
ggsave(file.path(opt$out_dir, paste0("DSG_counts_", param, ".pdf")), g, width = 8, height = 0.25 * nrow(cnt) + 2)

## overlap of off-targets between comparisons
if (ncol(bin) >= 2) {
  pdf(file.path(opt$out_dir, paste0("UpSet_", param, ".pdf")), width = 12, height = 7, onefile = FALSE)
  print(upset(as.data.frame(bin), nsets = min(ncol(bin), 40), order.by = "freq", nintersects = 40))
  dev.off()
}

## each comparison vs the reference compound (e.g. internal compound vs risdiplam at the same dose multiple)
if (nzchar(opt$reference_regex)) {
  ref_col <- grep(opt$reference_regex, colnames(dpsi), value = TRUE)[1]
  for (cc in setdiff(colnames(dpsi), ref_col)) {
    d <- tibble(gene = rownames(dpsi), x = dpsi[[ref_col]], y = dpsi[[cc]]) %>% filter(!(is.na(x) & is.na(y))) %>%
      mutate(across(c(x, y), ~ replace_na(.x, 0)))
    p <- ggplot(d, aes(x, y)) + geom_abline(linetype = 2, colour = "grey60") + geom_point(alpha = 0.6) +
      geom_text_repel(aes(label = gene), size = 2.5, max.overlaps = 30) +
      labs(x = paste0("|dPSI| ", ref_col), y = paste0("|dPSI| ", cc), title = "Gene-level |dPSI| (0 = not a DSG)") + theme_bw()
    ggsave(file.path(opt$out_dir, paste0("scatter_", cc, "_vs_reference.pdf")), p, width = 7, height = 6)
  }
}
