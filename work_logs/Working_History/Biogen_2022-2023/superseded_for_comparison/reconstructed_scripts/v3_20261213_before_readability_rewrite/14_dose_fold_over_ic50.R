#!/usr/bin/env Rscript
# Dose design of the compound RNA-seq studies: actual fold over the cell-line-specific IC50 for each nominal dose, and
# grouping of comparisons by that fold rather than by nominal nM.
# Source: HTT_OT_20221122_ZG.pptx slide 3 "RNA-seq Study #1" (and later HTT_OT versions): per compound CRL/internal HTRF IC50,
#   internal iPSC and NGN2 qPCR IC50; "~3x IC50 dose" and "~10x IC50 dose" with "Actual X-fold IC50 (iPSC) / (NGN2)".
#   One nominal dose is used for both cell lines, so the actual fold differs between them (e.g. 12 nM = 1.12x in iPSC,
#   3.97x in NGN2); that is why later comparisons were grouped by actual fold (e.g. "NGN2 ~4x", "NGN2 ~9-16x", "iPSC ~7-10x").
# Rounding to 2 decimals as on the slide.  The bin edges below are my choice (geometric midpoints), not from the slides.
# Usage: Rscript 14_dose_fold_over_ic50.R design.csv out.csv     design columns: compound, dose_nM, and one ic50_<cell> per cell
#        Rscript 14_dose_fold_over_ic50.R --selftest
suppressPackageStartupMessages(library(tidyverse))
fold_table <- function(d) {
  d %>% pivot_longer(starts_with("ic50_"), names_to = "cell", names_prefix = "ic50_", values_to = "ic50_nM") %>%
    mutate(fold = round(dose_nM / ic50_nM, 2),
           fold_bin = cut(fold, c(0, sqrt(3), sqrt(30), sqrt(300), Inf), labels = c("~1x", "~3x", "~10x", ">~17x"), right = FALSE))
}
a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  # numbers copied from the slide (compound names omitted): dose, iPSC IC50, NGN2 IC50, expected folds
  d <- tribble(~compound, ~dose_nM, ~ic50_iPSC, ~ic50_NGN2,
               "cpdA", 12, 10.75, 3.023,  "cpdA", 40, 10.75, 3.023,
               "cpdB", 45, 14.14, 7.6185, "cpdB", 150, 14.14, 7.6185,
               "cpdC", 261, 101.5, 65.19, "cpdC", 870, 101.5, 65.19,
               "cpdD", 300, 81.68, 68.31)
  exp <- c(1.12, 3.97, 3.72, 13.23, 3.18, 5.91, 10.61, 19.69, 2.57, 4.00, 8.57, 13.35, 3.67, 4.39)
  r <- fold_table(d); print(r, n = Inf)
  stopifnot(isTRUE(all.equal(r$fold, exp)))
  cat("selftest PASSED (14/14 slide folds reproduced)\n"); quit(status = 0)
}
stopifnot(length(a) == 2)
r <- fold_table(read.csv(a[1], check.names = FALSE)); write.csv(r, a[2], row.names = FALSE); print(r, n = Inf)
