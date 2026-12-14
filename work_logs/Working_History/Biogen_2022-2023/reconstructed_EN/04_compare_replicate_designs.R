#!/usr/bin/env Rscript
# =============================================================================
# 04_compare_replicate_designs.R  --  do DSGs change when one replicate is dropped (4 vs 4 → 3 vs 3)
# =============================================================================
#
# [Goal]
#   Answers the design question: are 3 replicates per group enough, or are 4 required.
#
# [Position in the workflow]
#   01 (rerun with EXCLUDE_PATTERN=rep4) → 02 → 03
#   one binary_*.csv from each design  →  [04 this script]
#
# [Input] positional arguments
#   $1  binary_*.csv of 4 vs 4 (output of 03)
#   $2  binary_*.csv of 3 vs 3 (same cell line, same comparisons)
#   $3  output directory
#
# [Output]
#   4vs4_vs_3vs3_overlap.csv   per comparison: shared / 4vs4 only / 3vs3 only / Jaccard
#   UpSet_4vs4_3vs3.pdf        overlap plot of all columns
#
# [Steps]
#   Step 1  read both matrices, prefix column names with the design, merge by gene
#   Step 2  overlap per comparison
#   Step 3  write table, draw UpSet
#
# [Source] 4vs3_3vs3.R (2023-09-25)
# =============================================================================


suppressPackageStartupMessages({
  library(tidyverse)   # Table wrangling
  library(UpSetR)      # Multi-set overlap plots
})


# Step 1 · Read and merge ------------------------------------------------------

a <- commandArgs(TRUE)
f4 <- a[1]
f3 <- a[2]
out <- a[3]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# Read one 0/1 matrix (rows = genes); prefix columns with "4vs4_" / "3vs3_"
rd <- function(f, tag)
  read.csv(f, check.names = FALSE) %>% column_to_rownames("gene") %>% rename_with(~ paste0(tag, "_", .x))

m <- merge(rd(f4, "4vs4"), rd(f3, "3vs3"), by = 0, all = TRUE) %>% column_to_rownames("Row.names")
m[is.na(m)] <- 0       # A gene absent from a design = not a DSG


# Step 2 · Per-comparison statistics -------------------------------------------
# Only comparisons present in both designs

cmp <- intersect(sub("^4vs4_", "", grep("^4vs4_", names(m), value = TRUE)),
                 sub("^3vs3_", "", grep("^3vs3_", names(m), value = TRUE)))

res <- map_dfr(cmp, function(cc) {
  x <- m[[paste0("4vs4_", cc)]]
  y <- m[[paste0("3vs3_", cc)]]
  tibble(comparison = cc,
         both      = sum(x & y),
         only_4vs4 = sum(x & !y),                       # Genes lost with fewer replicates
         only_3vs3 = sum(!x & y),                       # Genes newly appearing with fewer replicates
         jaccard   = sum(x & y) / max(1, sum(x | y)))   # Intersection / union
})


# Step 3 · Output --------------------------------------------------------------

write.csv(res, file.path(out, "4vs4_vs_3vs3_overlap.csv"), row.names = FALSE)
print(res)

pdf(file.path(out, "UpSet_4vs4_3vs3.pdf"), width = 12, height = 7, onefile = FALSE)
print(upset(m, nsets = ncol(m), order.by = "freq"))
dev.off()
