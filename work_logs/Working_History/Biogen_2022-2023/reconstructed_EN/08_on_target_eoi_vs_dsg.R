#!/usr/bin/env Rscript
# =============================================================================
# 08_on_target_eoi_vs_dsg.R  --  on-target effect versus number of off-targets
# =============================================================================
#
# [Goal]
#   Show two things side by side per comparison: how strong the dPSI of the event of interest (eoi) is,
#   and how many off-target DSGs there are. A good compound/dose = strong on-target and few DSGs.
#   The default event of interest is the HTT Ex49N skipping junction chr4:3212709-3213958 (hg38).
#
# [Position in the workflow]
#   *_master_table.csv of 02 (event of interest) ──┐
#                                         ├→ [08 this script]
#   binary_*.csv of 03 (number of DSGs) ───────────┘
#
# [Input]
#   --master_dir  directory with the master table of each comparison
#   --binary      binary_*.csv from 03
#   Optional --junction chr4:3212709-3213958  --algorithm leafcutter  --sign negative|positive|any
#
# [Output] --out_dir
#   eoi_dPSI_vs_nDSG.csv   one row per comparison
#   eoi_dPSI_vs_nDSG.pdf   three aligned panels: label | event-of-interest dPSI | number of DSGs
#
# [Steps]
#   Step 0  load packages, read arguments
#   Step 1  two helper functions: junction matching, dose labels
#   Step 2  take the dPSI of the target junction from each master table
#   Step 3  count DSGs and merge with step 2
#   Step 4  draw the three panels
#
# [Value definition]
#   Only LeafCutter rows of the target junction with dPSI < 0 (less skipping junction after treatment = more exon inclusion);
#   the most negative row per comparison. Doses are padded to 5-digit nM (00300nM) so label sorting = dose sorting.
#
# [Differences from the original code]
#   Junction / tool / direction became arguments; junctions are matched numerically (original grep'ed a literal string);
#   comparisons without a target row stay as NA (the original silently dropped them at merge); compound IDs no longer hard-coded.
#
# [Usage]
#   Rscript 08_on_target_eoi_vs_dsg.R --master_dir filt --binary dsg/binary_*.csv --out_dir eoi
#
# [Source] 01_Projects/TST12188/code/R_code_raw_12188.R, about lines 727-960 ("eoi" section, 2023)
# =============================================================================


# Step 0 · Load packages, read command-line arguments --------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # Table wrangling, string matching, plotting
  library(data.table)   # fread / fwrite
  library(gridExtra)    # grid.arrange: three panels side by side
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

opt <- parse_cli(list(master_dir = NA_character_, binary = NA_character_, out_dir = NA_character_,
                      pattern = "_master_table\\.csv$", junction = "chr4:3212709-3213958",
                      algorithm = "leafcutter", sign = "negative"))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

# Split "chr4:3212709-3213958" into chromosome, start, end
j <- str_match(opt$junction, "^(chr[^:]+):(\\d+)-(\\d+)$")
stopifnot(!is.na(j[1]))
j_chr <- j[2]
j_s <- as.numeric(j[3])
j_e <- as.numeric(j[4])


# Step 1 · Helper functions ----------------------------------------------------

# TRUE if any "chr:start-end" or "chr:start:end" in Event_info equals the target junction
has_junction <- function(info) {
  m <- str_match_all(info, "(chr[A-Za-z0-9_]+):(\\d+)[-:](\\d+)")
  vapply(m, function(x) any(x[, 2] == j_chr & as.numeric(x[, 3]) == j_s & as.numeric(x[, 4]) == j_e), TRUE)
}

# Unify dose labels: "..._300nM_..." → "00300nM", "..._1.5uM_..." → "01500nM"; unchanged if no dose
dose_label <- function(cmp) {
  vapply(cmp, function(x) {
    m <- str_match(x, "(?i)([0-9.]+)\\s*(nM|uM)")
    if (is.na(m[1])) return(x)
    nm <- as.numeric(m[2]) * ifelse(tolower(m[3]) == "um", 1000, 1)
    sub(m[1], sprintf("%05dnM", round(nm)), x, fixed = TRUE)
  }, "", USE.NAMES = FALSE)
}


# Step 2 · Event-of-interest dPSI per comparison -------------------------------

files <- list.files(opt$master_dir, pattern = opt$pattern, full.names = TRUE)
stopifnot(length(files) > 0)

eoi <- map_dfr(files, function(f) {
  cmp <- sub(opt$pattern, "", basename(f))                        # File name → comparison name
  tb <- fread(f, select = c("geneSymbol", "Algorithm", "dPSI", "FDR", "Event_info"))

  # Chosen tool + target junction + chosen direction
  hit <- tb %>% filter(Algorithm == opt$algorithm, !is.na(Event_info), has_junction(Event_info))
  hit <- switch(opt$sign, negative = filter(hit, dPSI < 0), positive = filter(hit, dPSI > 0), any = hit)

  # Keep an NA row when not found, to show which comparisons are missing
  if (nrow(hit) == 0) return(tibble(comparison = cmp, n_rows = 0L, dPSI_eoi = NA_real_, FDR_eoi = NA_real_))

  best <- if (opt$sign == "positive") which.max(hit$dPSI) else which.max(abs(hit$dPSI))
  tibble(comparison = cmp, n_rows = nrow(hit), dPSI_eoi = hit$dPSI[best], FDR_eoi = hit$FDR[best])
})


# Step 3 · Count DSGs and merge ------------------------------------------------

bin <- fread(opt$binary, data.table = FALSE)
ndsg <- tibble(comparison = colnames(bin)[-1], nDSG = colSums(bin[, -1, drop = FALSE]))   # Column 1 is the gene name

res <- full_join(eoi, ndsg, by = "comparison") %>% mutate(label = dose_label(comparison)) %>% arrange(label)

# Warn when comparison names of the two inputs do not match (usually inconsistent naming)
unmatched <- setdiff(union(eoi$comparison, ndsg$comparison), intersect(eoi$comparison, ndsg$comparison))
if (length(unmatched)) message("comparisons present in only one input (check names): ", paste(unmatched, collapse = ", "))

fwrite(res, file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.csv"))
message(sprintf("%d comparisons; eoi found in %d; %s", nrow(res), sum(!is.na(res$dPSI_eoi)), opt$junction))


# Step 4 · Three aligned panels ------------------------------------------------
# The three plots share one factor order, so after coord_flip each line is the same comparison

res$label <- factor(res$label, levels = rev(res$label))
# The two right panels do not repeat labels
th <- theme_bw() + theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), axis.title.y = element_blank())

p1 <- ggplot(res, aes(label, 1)) +                      # Left panel: text labels only
  geom_text(aes(label = label), hjust = 1, size = 3) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 1.05)) +
  theme_void()
p2 <- ggplot(res, aes(label, dPSI_eoi)) +               # Middle panel: on-target dPSI
  geom_col(fill = "firebrick", na.rm = TRUE) +
  coord_flip() +
  th +
  labs(y = paste0("dPSI at ", opt$junction))
p3 <- ggplot(res, aes(label, nDSG)) +                   # Right panel: number of off-target genes
  geom_col(fill = "steelblue") +
  geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() +
  th +
  labs(y = "Number of DSGs") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15)))

pdf(file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.pdf"), width = 12, height = 0.25 * nrow(res) + 2)
grid.arrange(p1, p2, p3, ncol = 3, widths = c(3 / 9, 2 / 9, 5 / 9))
invisible(dev.off())
