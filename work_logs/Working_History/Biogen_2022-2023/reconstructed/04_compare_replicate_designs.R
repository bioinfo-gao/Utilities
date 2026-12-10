#!/usr/bin/env Rscript
# Does dropping one replicate (4-vs-4 -> 3-vs-3) change which genes are called DSG?   (from 4vs3_3vs3.R, 2023-09-25)
# Input: two binary_*.csv matrices from 03_dsg_gene_summary.R for the same cell line, run with the two designs.
# Output per comparison: genes found in both / only 4vs4 / only 3vs3, plus an UpSet of all columns.
suppressPackageStartupMessages({library(tidyverse); library(UpSetR)})
a <- commandArgs(TRUE); f4 <- a[1]; f3 <- a[2]; out <- a[3]; dir.create(out, recursive = TRUE, showWarnings = FALSE)
rd <- function(f, tag) read.csv(f, check.names = FALSE) %>% column_to_rownames("gene") %>% rename_with(~ paste0(tag, "_", .x))
m <- merge(rd(f4, "4vs4"), rd(f3, "3vs3"), by = 0, all = TRUE) %>% column_to_rownames("Row.names")
m[is.na(m)] <- 0
cmp <- intersect(sub("^4vs4_", "", grep("^4vs4_", names(m), value = TRUE)), sub("^3vs3_", "", grep("^3vs3_", names(m), value = TRUE)))
res <- map_dfr(cmp, function(cc) { x <- m[[paste0("4vs4_", cc)]]; y <- m[[paste0("3vs3_", cc)]]
  tibble(comparison = cc, both = sum(x & y), only_4vs4 = sum(x & !y), only_3vs3 = sum(!x & y),
         jaccard = sum(x & y) / max(1, sum(x | y))) })
write.csv(res, file.path(out, "4vs4_vs_3vs3_overlap.csv"), row.names = FALSE); print(res)
pdf(file.path(out, "UpSet_4vs4_3vs3.pdf"), width = 12, height = 7, onefile = FALSE)
print(upset(m, nsets = ncol(m), order.by = "freq")); dev.off()
