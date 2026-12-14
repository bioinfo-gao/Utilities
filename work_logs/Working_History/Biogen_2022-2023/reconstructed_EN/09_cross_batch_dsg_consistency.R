#!/usr/bin/env Rscript
# =============================================================================
# 09_cross_batch_dsg_consistency.R  --  are DSGs consistent across batches and doses
# =============================================================================
#
# [Goal]
#   The same compound was run in several RNA-seq batches: do off-target genes reproduce?
#   Are DSGs at a low dose multiple also present at the high dose?
#
# [Position in the workflow]
#   Run 01 → 02 → 03 for each batch to get its summarytable
#                                        ↓
#                               [09 this script]
#
# [Input] --design design.tsv, one comparison per row, columns:
#   batch         batch (then 1 = TST11872, 2 = TST11955, 3 = TST12086)
#   summarytable  path of the summarytable_*.csv from script 03 for that batch
#   comparison    suffix after "dPSI_" in that table
#   cell, compound, dose
#
# [Output] --out_dir; three parts answer three questions
#   A_per_batch/                     per batch x cell x dose: gene x compound |dPSI| table and heatmap
#   B_per_compound_across_batches/   per compound: heatmap of batches side by side
#   B_batch_pair_DSG_overlap.csv     DSG intersection and Jaccard between batch pairs
#   C_3x_supported_by_10x.csv        how many low-multiple DSGs also appear at the high multiple
#
# [Steps]
#   Step 0  load packages, read arguments and design table
#   Step 1  read all summarytables into one long table
#   Step A  by batch
#   Step B  by compound across batches
#   Step C  is the low dose supported by the high dose
#
# [Caution]
#   The definition of part C is inferred: the part of the original code that built "3x_supported_by_10x" was not recovered.
#   Defined here as "a DSG at the low multiple that is also a DSG at the high multiple for the same compound/cell/batch". Confirm before reuse.
#
# [Usage]
#   Rscript 09_cross_batch_dsg_consistency.R --design design.tsv --out_dir xbatch [--low 3x --high 10x --min_rowsum 0.1]
#
# [Source] 01_Projects/TST12086/code/12086.R (2023-03 to 07): A about lines 44-265, B about lines 1095-1170,
#          C follows lines 339 and 945. The original renamed doses compound by compound with gsub (150nM → 10x); here the design table gives it once.
# =============================================================================


# Step 0 · Load packages, read arguments ---------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling
  library(data.table)   # fread / fwrite
  library(pheatmap)     # Heatmap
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

opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, low = "3x", high = "10x", min_rowsum = 0.1))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

des <- fread(opt$design) %>% mutate(batch = as.character(batch))
# All columns present, and each batch x cell x compound x dose may appear only once
stopifnot(all(c("batch", "summarytable", "comparison", "cell", "compound", "dose") %in% names(des)),
          !anyDuplicated(des[, c("batch", "cell", "compound", "dose")]))


# Step 1 · Read into a long table ----------------------------------------------
# One row = one gene x one row of the design table; dPSI NA means not a DSG in that comparison

long <- des %>% group_by(summarytable) %>% group_modify(function(d, k) {    # Read each file only once
  st <- fread(k$summarytable, data.table = FALSE)
  miss <- setdiff(paste0("dPSI_", d$comparison), names(st))
  if (length(miss)) stop(k$summarytable, ": missing columns ", paste(miss, collapse = ", "))
  map_dfr(seq_len(nrow(d)), function(i)
    tibble(geneSymbol = st$geneSymbol, dPSI = st[[paste0("dPSI_", d$comparison[i])]]) %>%
      bind_cols(d[i, c("batch", "cell", "compound", "dose")]))
}) %>% ungroup() %>% select(-summarytable)

# Heatmap helper: no clustering (keep given order); skip empty matrices; no gene names above 300 rows
hm <- function(m, f, ...) {
  if (nrow(m) < 1 || ncol(m) < 1) return(invisible(NULL))
  pheatmap(m, cluster_rows = FALSE, cluster_cols = FALSE, fontsize = 9, fontsize_row = 6, show_rownames = nrow(m) <= 300,
           filename = f, width = max(5, 0.5 * ncol(m) + 3), height = min(40, max(5, 0.08 * nrow(m) + 2)), ...)
}


# Step A · By batch: gene x compound -------------------------------------------
# Non-DSG cells stay NA (light grey in the heatmap)

dir.create(file.path(opt$out_dir, "A_per_batch"), showWarnings = FALSE)
a_cnt <- long %>% filter(!is.na(dPSI)) %>% count(batch, cell, dose, compound, name = "nDSG")

for (g in split(long, list(long$batch, long$cell, long$dose), drop = TRUE)) {
  w <- g %>% filter(!is.na(dPSI)) %>% transmute(geneSymbol, compound, absdPSI = abs(dPSI)) %>%
    pivot_wider(names_from = compound, values_from = absdPSI) %>% column_to_rownames("geneSymbol")
  w <- w[order(-apply(w, 1, max, na.rm = TRUE)), , drop = FALSE]        # Sort by row maximum, descending
  tag <- sprintf("DSG_absdPSI_batch%s_%s_%s", g$batch[1], g$cell[1], g$dose[1])
  write.csv(w, file.path(opt$out_dir, "A_per_batch", paste0(tag, ".csv")), quote = FALSE)
  hm(as.matrix(w), file.path(opt$out_dir, "A_per_batch", paste0(tag, ".pdf")), main = tag, na_col = "grey95")
}
fwrite(a_cnt, file.path(opt$out_dir, "A_nDSG_per_batch_cell_dose_compound.csv"))


# Step B · By compound across batches ------------------------------------------
# Unlike A: missing is 0 here, and only genes with row sum > min_rowsum are kept (original definition)

dir.create(file.path(opt$out_dir, "B_per_compound_across_batches"), showWarnings = FALSE)
b_sum <- list()
for (cp in unique(long$compound)) {
  g <- long %>% filter(compound == cp)
  if (n_distinct(g$batch) < 2) next                      # Skip compounds run in only one batch

  # Column = cell.dose.batch
  w <- g %>% mutate(col = paste(cell, dose, paste0("batch", batch), sep = "."), absdPSI = abs(dPSI)) %>%
    filter(!is.na(absdPSI)) %>% select(geneSymbol, col, absdPSI) %>%
    pivot_wider(names_from = col, values_from = absdPSI, values_fill = 0) %>% column_to_rownames("geneSymbol")

  # Column order: cell → high dose first → batch
  ord <- g %>% distinct(cell, dose, batch) %>% arrange(cell, desc(dose == opt$high), dose, batch) %>%
    mutate(col = paste(cell, dose, paste0("batch", batch), sep = ".")) %>% pull(col)
  ord <- ord[ord %in% colnames(w)]
  w <- w[, ord, drop = FALSE]

  # Sort rows by the first column, then drop genes with very weak signal
  w <- w[order(-w[[1]]), , drop = FALSE]
  w <- w[rowSums(w) > opt$min_rowsum, , drop = FALSE]

  f <- file.path(opt$out_dir, "B_per_compound_across_batches", paste0("compound_", cp, "_DSG_absdPSI_across_batches"))
  write.csv(w, paste0(f, ".csv"), quote = FALSE)
  hm(as.matrix(w), paste0(f, ".pdf"), main = cp)

  # Pairwise comparison of DSG sets between batches at the same cell and dose
  for (cd in split(g, list(g$cell, g$dose), drop = TRUE)) {
    bs <- sort(unique(cd$batch))
    if (length(bs) < 2) next
    for (p in combn(bs, 2, simplify = FALSE)) {
      s1 <- cd$geneSymbol[cd$batch == p[1] & !is.na(cd$dPSI)]
      s2 <- cd$geneSymbol[cd$batch == p[2] & !is.na(cd$dPSI)]
      b_sum[[length(b_sum) + 1]] <- tibble(compound = cp, cell = cd$cell[1], dose = cd$dose[1], batch_a = p[1], batch_b = p[2],
        n_a = length(s1), n_b = length(s2), shared = length(intersect(s1, s2)),
        jaccard = ifelse(length(union(s1, s2)) == 0, NA, length(intersect(s1, s2)) / length(union(s1, s2))))
    }
  }
}
fwrite(bind_rows(b_sum), file.path(opt$out_dir, "B_batch_pair_DSG_overlap.csv"))


# Step C · Are low-dose DSGs supported by the high dose ------------------------
# Compared within the same batch, cell and compound (see [Caution] in the file header)

c_tab <- long %>% filter(!is.na(dPSI), dose %in% c(opt$low, opt$high)) %>% distinct(batch, cell, compound, dose, geneSymbol) %>%
  group_by(batch, cell, compound) %>%
  summarise(n_low = sum(dose == opt$low), n_high = sum(dose == opt$high),
            n_low_supported_by_high = length(intersect(geneSymbol[dose == opt$low], geneSymbol[dose == opt$high])), .groups = "drop")
fwrite(c_tab, file.path(opt$out_dir, sprintf("C_%s_supported_by_%s.csv", opt$low, opt$high)))
print(c_tab)
