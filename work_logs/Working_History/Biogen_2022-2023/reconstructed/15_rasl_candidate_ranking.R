#!/usr/bin/env Rscript
# Candidate off-target genes for a RASL-seq panel (targeted splicing readout for many compounds/doses at low cost).
# Source: 04_Presentations/ZG/For_Dann_personal_meet/SMA/Bioinformatics_consideration-1005-2022.pptx:
#   slide 9 "Genes with largest |dPSI|": genes x (reference drug 10x, 3x, second drug 10x, 3x) |dPSI| table; NA shown as 0;
#   row order = sum of the reference drug's |dPSI| over its two doses (inferred: all 30 rows of the slide follow it exactly);
#   slide 8: donor-site sequence vs the risdiplam consensus; slides 10-13: sashimi plot per candidate (manual check);
#   toxicology relevance was discussed but is a manual column here.
# Input: 03's summarytable (dPSI_<comparison> columns); optional 11's per-event mismatch table (min mismatch per gene).
# Usage: Rscript 15_rasl_candidate_ranking.R --summarytable S.csv --rank_regex REF_ --out OUT.csv [--show_regex .] [--top 50]
#          [--motif x_5ss_mismatch.tsv]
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
opt <- parse_cli(list(summarytable = NA_character_, rank_regex = NA_character_, out = NA_character_,
                      show_regex = ".", top = 50, motif = ""))
st <- fread(opt$summarytable, data.table = FALSE)
dcols <- grep("^dPSI_", names(st), value = TRUE)
show <- grep(opt$show_regex, dcols, value = TRUE); rk <- grep(opt$rank_regex, dcols, value = TRUE)
stopifnot(length(rk) > 0)
m <- abs(as.matrix(st[, union(show, rk), drop = FALSE])); m[is.na(m)] <- 0
res <- data.frame(geneSymbol = st$geneSymbol, m, check.names = FALSE) %>%
  mutate(rank_score = rowSums(m[, rk, drop = FALSE]), n_comparisons_DSG = rowSums(m > 0)) %>%
  arrange(desc(rank_score)) %>% mutate(rank = row_number())
if (nzchar(opt$motif)) {
  mm <- fread(opt$motif) %>% group_by(gene) %>% summarise(min_mismatch = min(n_mismatch), any_nga_gt = max(nga_gt))
  res <- left_join(res, mm, by = c(geneSymbol = "gene"))
}
res$sashimi_checked <- ""; res$tox_note <- ""            # filled by hand, as in 2022
res <- head(res, opt$top)
fwrite(res, opt$out); message(sprintf("ranked by sum of |dPSI| in: %s ; wrote top %d", paste(rk, collapse = ", "), nrow(res)))
