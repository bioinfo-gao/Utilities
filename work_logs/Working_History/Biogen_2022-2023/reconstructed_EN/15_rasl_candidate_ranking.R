#!/usr/bin/env Rscript
# =============================================================================
# 15_rasl_candidate_ranking.R  --  pick off-target candidate genes for a RASL-seq panel
# =============================================================================
#
# [Goal]
#   Which genes to put on the RASL-seq panel (targeted splicing readout, cheap for many compounds/doses):
#   rank by the size of splicing changes caused by the reference drug and take the top N.
#
# [Position in the workflow]
#   summarytable of 03 (required) ──┐
#                                ├→ [15 this script] → inspect sashimi (06) by hand, fill in tox notes
#   mismatch table of 11 (optional) ┘
#
# [Input]
#   --summarytable  wide table of 03 (dPSI_<comparison> columns)
#   --rank_regex    comparisons used for ranking (names of the reference drug comparisons)
#   Optional --show_regex (comparisons to show in the table) --top 50  --motif x_5ss_mismatch.tsv
#
# [Output] CSV given by --out: gene, |dPSI| per comparison, rank_score, rank, and two empty manual columns
#
# [Steps]
#   Step 0  load packages, read arguments
#   Step 1  take the dPSI matrix (NA = 0)
#   Step 2  score and sort
#   Step 3  optionally add splice site mismatches
#   Step 4  take the top N and write
#
# [Ranking rule]  rank_score = sum of |dPSI| over the reference drug doses.
#   Inferred backwards from the slide table (row order matches exactly); no code survived.
#
# [Usage]
#   Rscript 15_rasl_candidate_ranking.R --summarytable S.csv --rank_regex REF_ --out OUT.csv \
#           [--show_regex .] [--top 50] [--motif x_5ss_mismatch.tsv]
#
# [Source] Bioinformatics_consideration-1005-2022.pptx: ranking table p.9, donor sequences p.8,
#          sashimi plots of each candidate p.10-13
# =============================================================================


# Step 0 · Load packages, read command-line arguments --------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling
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

opt <- parse_cli(list(summarytable = NA_character_, rank_regex = NA_character_, out = NA_character_,
                      show_regex = ".", top = 50, motif = ""))


# Step 1 · dPSI matrix ---------------------------------------------------------

st <- fread(opt$summarytable, data.table = FALSE)
dcols <- grep("^dPSI_", names(st), value = TRUE)
show <- grep(opt$show_regex, dcols, value = TRUE)      # Display columns
rk <- grep(opt$rank_regex, dcols, value = TRUE)        # Ranking columns (reference drug)
stopifnot(length(rk) > 0)

m <- abs(as.matrix(st[, union(show, rk), drop = FALSE]))
m[is.na(m)] <- 0                                       # 0 where not a DSG


# Step 2 · Score and sort ------------------------------------------------------

res <- data.frame(geneSymbol = st$geneSymbol, m, check.names = FALSE) %>%
  mutate(rank_score = rowSums(m[, rk, drop = FALSE]),      # Ranking score
         n_comparisons_DSG = rowSums(m > 0)) %>%           # Number of comparisons affected
  arrange(desc(rank_score)) %>%
  mutate(rank = row_number())


# Step 3 · Add splice site mismatches (optional) -------------------------------
# For genes with several events take the fewest mismatches

if (nzchar(opt$motif)) {
  mm <- fread(opt$motif) %>% group_by(gene) %>% summarise(min_mismatch = min(n_mismatch), any_nga_gt = max(nga_gt))
  res <- left_join(res, mm, by = c(geneSymbol = "gene"))
}


# Step 4 · Output --------------------------------------------------------------

res$sashimi_checked <- ""      # These two columns are left for manual entry (as in 2022)
res$tox_note <- ""
res <- head(res, opt$top)
fwrite(res, opt$out)
message(sprintf("ranked by sum of |dPSI| in: %s ; wrote top %d", paste(rk, collapse = ", "), nrow(res)))
