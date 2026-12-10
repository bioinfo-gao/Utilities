#!/usr/bin/env Rscript
# On-target vs off-target per comparison: dPSI of the on-target event of interest (eoi) next to the number of DSGs.
# Reconstructed from 01_Projects/TST12188/code/R_code_raw_12188.R lines ~727-960 ("eoi" section, 2023):
#  1) grep the eoi skipping junction (HTT Ex49N: chr4:3212709-3213958, hg38) in every comparison's master table
#  2) keep LeafCutter rows of that junction with dPSI < 0 (treatment lowers skipping-junction usage = exon inclusion up)
#  3) per comparison keep the most negative dPSI;  merge with the DSG count per comparison
#  4) label "cell-compound-00300nM" (uM -> nM, zero-padded to 5 digits so labels sort by dose)
#  5) three aligned panels (label | eoi dPSI bars | DSG count bars), coord_flip, widths 3/9, 2/9, 5/9
# Changes vs original: junction/algorithm/sign are parameters; junction matched numerically on any "chr:start-end" or
# "chr:start:end" inside Event_info (the original grep'ed the literal "coord:chr4:3212709-3213958"); comparisons without
# an eoi row are kept with NA (the original dropped them silently in the merge); compound IDs not hard-coded.
# Usage: Rscript 08_on_target_eoi_vs_dsg.R --master_dir DIR --binary binary_*.csv --out_dir OUT
#          [--junction chr4:3212709-3213958] [--algorithm leafcutter] [--sign negative|positive|any]
suppressPackageStartupMessages({library(tidyverse); library(data.table); library(gridExtra)})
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
opt <- parse_cli(list(master_dir = NA_character_, binary = NA_character_, out_dir = NA_character_,
                      pattern = "_master_table\\.csv$", junction = "chr4:3212709-3213958",
                      algorithm = "leafcutter", sign = "negative"))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)
j <- str_match(opt$junction, "^(chr[^:]+):(\\d+)-(\\d+)$"); stopifnot(!is.na(j[1]))
j_chr <- j[2]; j_s <- as.numeric(j[3]); j_e <- as.numeric(j[4])

has_junction <- function(info) {      # TRUE if any chr:start[-:]end inside Event_info equals the eoi junction
  m <- str_match_all(info, "(chr[A-Za-z0-9_]+):(\\d+)[-:](\\d+)")
  vapply(m, function(x) any(x[, 2] == j_chr & as.numeric(x[, 3]) == j_s & as.numeric(x[, 4]) == j_e), TRUE)
}
dose_label <- function(cmp) {         # "..._300nM_..." / "..._1.5uM_..." -> "00300nM" / "01500nM"; others unchanged
  vapply(cmp, function(x) {
    m <- str_match(x, "(?i)([0-9.]+)\\s*(nM|uM)")
    if (is.na(m[1])) return(x)
    nm <- as.numeric(m[2]) * ifelse(tolower(m[3]) == "um", 1000, 1)
    sub(m[1], sprintf("%05dnM", round(nm)), x, fixed = TRUE)
  }, "", USE.NAMES = FALSE)
}

files <- list.files(opt$master_dir, pattern = opt$pattern, full.names = TRUE)
stopifnot(length(files) > 0)
eoi <- map_dfr(files, function(f) {
  cmp <- sub(opt$pattern, "", basename(f))
  tb <- fread(f, select = c("geneSymbol", "Algorithm", "dPSI", "FDR", "Event_info"))
  hit <- tb %>% filter(Algorithm == opt$algorithm, !is.na(Event_info), has_junction(Event_info))
  hit <- switch(opt$sign, negative = filter(hit, dPSI < 0), positive = filter(hit, dPSI > 0), any = hit)
  if (nrow(hit) == 0) return(tibble(comparison = cmp, n_rows = 0L, dPSI_eoi = NA_real_, FDR_eoi = NA_real_))
  best <- if (opt$sign == "positive") which.max(hit$dPSI) else which.max(abs(hit$dPSI))
  tibble(comparison = cmp, n_rows = nrow(hit), dPSI_eoi = hit$dPSI[best], FDR_eoi = hit$FDR[best])
})
bin <- fread(opt$binary, data.table = FALSE)
ndsg <- tibble(comparison = colnames(bin)[-1], nDSG = colSums(bin[, -1, drop = FALSE]))
res <- full_join(eoi, ndsg, by = "comparison") %>% mutate(label = dose_label(comparison)) %>% arrange(label)
unmatched <- setdiff(union(eoi$comparison, ndsg$comparison), intersect(eoi$comparison, ndsg$comparison))
if (length(unmatched)) message("comparisons present in only one input (check names): ", paste(unmatched, collapse = ", "))
fwrite(res, file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.csv"))
message(sprintf("%d comparisons; eoi found in %d; %s", nrow(res), sum(!is.na(res$dPSI_eoi)), opt$junction))

res$label <- factor(res$label, levels = rev(res$label))
th <- theme_bw() + theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), axis.title.y = element_blank())
p1 <- ggplot(res, aes(label, 1)) + geom_text(aes(label = label), hjust = 1, size = 3) + coord_flip() +
  scale_y_continuous(limits = c(0, 1.05)) + theme_void()
p2 <- ggplot(res, aes(label, dPSI_eoi)) + geom_col(fill = "firebrick", na.rm = TRUE) + coord_flip() + th +
  labs(y = paste0("dPSI at ", opt$junction))
p3 <- ggplot(res, aes(label, nDSG)) + geom_col(fill = "steelblue") + geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() + th + labs(y = "Number of DSGs") + scale_y_continuous(expand = expansion(mult = c(0, 0.15)))
pdf(file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.pdf"), width = 12, height = 0.25 * nrow(res) + 2)
grid.arrange(p1, p2, p3, ncol = 3, widths = c(3 / 9, 2 / 9, 5 / 9))
invisible(dev.off())
