#!/usr/bin/env Rscript
# =============================================================================
# 14_dose_fold_over_ic50.R  --  convert nominal dose into "actual multiple of IC50"
# =============================================================================
#
# [Goal]
#   Two cell types get the same nominal dose (nM) but have different IC50, so the actual multiples differ a lot
#   (e.g. 12 nM is 1.12x in iPSC and 3.97x in NGN2).
#   So cross-cell comparisons should group by actual multiple, not by nM.
#
# [Position in the workflow]
#   Experimental design table → [this script] → decides which comparisons to view together in 03 / 09
#
# [Input] design.csv, columns: compound, dose_nM, one ic50_<cell> column per cell type
# [Output] out.csv, one row per compound x dose x cell: fold (two decimals) and fold_bin
#
# [Steps]
#   Step 1  function fold_table(): wide to long, compute fold and bin
#   Step 2  self-test (14 multiples from the slide)
#   Step 3  process the user's design table
#
# [Bins]  ~1x / ~3x / ~10x / >~17x; boundaries are geometric midpoints, chosen by me, not on the slides
#
# [Usage]
#   Rscript 14_dose_fold_over_ic50.R design.csv out.csv
#   Rscript 14_dose_fold_over_ic50.R --selftest
#
# [Source] HTT_OT_20221122_ZG.pptx page 3 "RNA-seq Study #1"
#          (CRL/internal HTRF IC50, internal iPSC and NGN2 qPCR IC50, two dose levels of about 3x and 10x)
# =============================================================================


suppressPackageStartupMessages(library(tidyverse))   # tidyr long/wide conversion, tribble


# Step 1 · Compute multiples ---------------------------------------------------

fold_table <- function(d) {
  d %>%
    # Each ic50_<cell> column becomes one row
    pivot_longer(starts_with("ic50_"), names_to = "cell", names_prefix = "ic50_", values_to = "ic50_nM") %>%
    mutate(fold = round(dose_nM / ic50_nM, 2),                 # Two decimals, as on the slide
           fold_bin = cut(fold, c(0, sqrt(3), sqrt(30), sqrt(300), Inf), labels = c("~1x", "~3x", "~10x", ">~17x"), right = FALSE))
}


# Step 2 · Self-test -----------------------------------------------------------

a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  # Numbers copied from the slide (compound names removed): dose, iPSC IC50, NGN2 IC50, expected multiples
  d <- tribble(~compound, ~dose_nM, ~ic50_iPSC, ~ic50_NGN2,
               "cpdA", 12, 10.75, 3.023,  "cpdA", 40, 10.75, 3.023,
               "cpdB", 45, 14.14, 7.6185, "cpdB", 150, 14.14, 7.6185,
               "cpdC", 261, 101.5, 65.19, "cpdC", 870, 101.5, 65.19,
               "cpdD", 300, 81.68, 68.31)
  exp <- c(1.12, 3.97, 3.72, 13.23, 3.18, 5.91, 10.61, 19.69, 2.57, 4.00, 8.57, 13.35, 3.67, 4.39)
  r <- fold_table(d)
  print(r, n = Inf)
  stopifnot(isTRUE(all.equal(r$fold, exp)))
  cat("selftest PASSED (14/14 slide folds reproduced)\n")
  quit(status = 0)
}


# Step 3 · Process the input file ----------------------------------------------

stopifnot(length(a) == 2)
r <- fold_table(read.csv(a[1], check.names = FALSE))
write.csv(r, a[2], row.names = FALSE)
print(r, n = Inf)
