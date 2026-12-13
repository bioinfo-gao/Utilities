#!/usr/bin/env Rscript
# Cross-batch / cross-dose consistency of differentially spliced genes (DSG) for compounds run in several RNA-seq batches.
# Reconstructed from 01_Projects/TST12086/code/12086.R (2023-03..07; batch 1 = TST11872, 2 = TST11955, 3 = TST12086):
#  A) per batch, per (cell line x dose multiple): take the dPSI_ columns of the 03 summarytable, abs(), one column per
#     compound, pheatmap without clustering                         (12086.R ~l.44-265, "DSG_3v3_3rd_dPSI_3x_iPSC_abs")
#  B) per compound, batch-vs-batch: merge the dPSI columns of two batches by gene (full join), NA -> 0, abs(),
#     columns ordered cell x dose x batch, rows sorted by the first column, keep rows with rowSums > 0.1, heatmap
#                                                                   (12086.R ~l.1095-1170, compound_*_induced_DSG_in_1st_and_2nd)
#  C) counts behind the "iPSC_3x_1st / iPSC_3x_supported_by_10x_1st" columns (12086.R l.339, l.945).  The code that built
#     those columns is NOT in the recovered files; here "3x supported by 10x" = DSG at the low multiple that is also a DSG
#     at the high multiple of the same compound/cell/batch (my reading of the column name -- check before reuse).
# The original renamed doses by gsub (150nM -> 10x, 45nM -> 3x) per compound; here a design sheet does that once.
# Usage: Rscript 09_cross_batch_dsg_consistency.R --design design.tsv --out_dir OUT [--low 3x --high 10x --min_rowsum 0.1]
#   design.tsv columns: batch  summarytable  comparison  cell  compound  dose
#     summarytable = path of 03's summarytable_minpadj_maxPdPSI_dPSI_*.csv; comparison = the suffix after "dPSI_" there.
suppressPackageStartupMessages({library(tidyverse); library(data.table); library(pheatmap)})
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
opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, low = "3x", high = "10x", min_rowsum = 0.1))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)
des <- fread(opt$design) %>% mutate(batch = as.character(batch))
stopifnot(all(c("batch", "summarytable", "comparison", "cell", "compound", "dose") %in% names(des)),
          !anyDuplicated(des[, c("batch", "cell", "compound", "dose")]))

## long table: one row per gene x design row; dPSI NA = not a DSG in that comparison
long <- des %>% group_by(summarytable) %>% group_modify(function(d, k) {
  st <- fread(k$summarytable, data.table = FALSE)
  miss <- setdiff(paste0("dPSI_", d$comparison), names(st))
  if (length(miss)) stop(k$summarytable, ": missing columns ", paste(miss, collapse = ", "))
  map_dfr(seq_len(nrow(d)), function(i)
    tibble(geneSymbol = st$geneSymbol, dPSI = st[[paste0("dPSI_", d$comparison[i])]]) %>%
      bind_cols(d[i, c("batch", "cell", "compound", "dose")]))
}) %>% ungroup() %>% select(-summarytable)
hm <- function(m, f, ...) {
  if (nrow(m) < 1 || ncol(m) < 1) return(invisible(NULL))
  pheatmap(m, cluster_rows = FALSE, cluster_cols = FALSE, fontsize = 9, fontsize_row = 6, show_rownames = nrow(m) <= 300,
           filename = f, width = max(5, 0.5 * ncol(m) + 3), height = min(40, max(5, 0.08 * nrow(m) + 2)), ...)
}

## A) per batch x cell x dose: genes x compounds |dPSI|
dir.create(file.path(opt$out_dir, "A_per_batch"), showWarnings = FALSE)
a_cnt <- long %>% filter(!is.na(dPSI)) %>% count(batch, cell, dose, compound, name = "nDSG")
for (g in split(long, list(long$batch, long$cell, long$dose), drop = TRUE)) {
  w <- g %>% filter(!is.na(dPSI)) %>% transmute(geneSymbol, compound, absdPSI = abs(dPSI)) %>%
    pivot_wider(names_from = compound, values_from = absdPSI) %>% column_to_rownames("geneSymbol")
  w <- w[order(-apply(w, 1, max, na.rm = TRUE)), , drop = FALSE]
  tag <- sprintf("DSG_absdPSI_batch%s_%s_%s", g$batch[1], g$cell[1], g$dose[1])
  write.csv(w, file.path(opt$out_dir, "A_per_batch", paste0(tag, ".csv")), quote = FALSE)
  hm(as.matrix(w), file.path(opt$out_dir, "A_per_batch", paste0(tag, ".pdf")), main = tag, na_col = "grey95")
}
fwrite(a_cnt, file.path(opt$out_dir, "A_nDSG_per_batch_cell_dose_compound.csv"))

## B) per compound: all batches side by side (NA -> 0, abs), rowSums filter
dir.create(file.path(opt$out_dir, "B_per_compound_across_batches"), showWarnings = FALSE)
b_sum <- list()
for (cp in unique(long$compound)) {
  g <- long %>% filter(compound == cp)
  if (n_distinct(g$batch) < 2) next
  w <- g %>% mutate(col = paste(cell, dose, paste0("batch", batch), sep = "."), absdPSI = abs(dPSI)) %>%
    filter(!is.na(absdPSI)) %>% select(geneSymbol, col, absdPSI) %>%
    pivot_wider(names_from = col, values_from = absdPSI, values_fill = 0) %>% column_to_rownames("geneSymbol")
  ord <- g %>% distinct(cell, dose, batch) %>% arrange(cell, desc(dose == opt$high), dose, batch) %>%
    mutate(col = paste(cell, dose, paste0("batch", batch), sep = ".")) %>% pull(col)
  ord <- ord[ord %in% colnames(w)]; w <- w[, ord, drop = FALSE]
  w <- w[order(-w[[1]]), , drop = FALSE]; w <- w[rowSums(w) > opt$min_rowsum, , drop = FALSE]
  f <- file.path(opt$out_dir, "B_per_compound_across_batches", paste0("compound_", cp, "_DSG_absdPSI_across_batches"))
  write.csv(w, paste0(f, ".csv"), quote = FALSE); hm(as.matrix(w), paste0(f, ".pdf"), main = cp)
  ## pairwise batch overlap of DSG sets for the same cell x dose
  for (cd in split(g, list(g$cell, g$dose), drop = TRUE)) {
    bs <- sort(unique(cd$batch)); if (length(bs) < 2) next
    for (p in combn(bs, 2, simplify = FALSE)) {
      s1 <- cd$geneSymbol[cd$batch == p[1] & !is.na(cd$dPSI)]; s2 <- cd$geneSymbol[cd$batch == p[2] & !is.na(cd$dPSI)]
      b_sum[[length(b_sum) + 1]] <- tibble(compound = cp, cell = cd$cell[1], dose = cd$dose[1], batch_a = p[1], batch_b = p[2],
        n_a = length(s1), n_b = length(s2), shared = length(intersect(s1, s2)),
        jaccard = ifelse(length(union(s1, s2)) == 0, NA, length(intersect(s1, s2)) / length(union(s1, s2))))
    }
  }
}
fwrite(bind_rows(b_sum), file.path(opt$out_dir, "B_batch_pair_DSG_overlap.csv"))

## C) low-multiple DSGs supported by the high multiple (same batch, cell, compound)
c_tab <- long %>% filter(!is.na(dPSI), dose %in% c(opt$low, opt$high)) %>% distinct(batch, cell, compound, dose, geneSymbol) %>%
  group_by(batch, cell, compound) %>%
  summarise(n_low = sum(dose == opt$low), n_high = sum(dose == opt$high),
            n_low_supported_by_high = length(intersect(geneSymbol[dose == opt$low], geneSymbol[dose == opt$high])), .groups = "drop")
fwrite(c_tab, file.path(opt$out_dir, sprintf("C_%s_supported_by_%s.csv", opt$low, opt$high)))
print(c_tab)
