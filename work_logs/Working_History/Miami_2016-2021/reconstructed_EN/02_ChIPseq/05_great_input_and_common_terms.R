#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 05  --  the two local steps before and after the GREAT web tool
# =============================================================================
#
# [Goal]
#   p53 ChIP-seq (CP-A cells, ABS vs ABS + 2-HOBA; method written by ZG for C. Gokulan, 2022-12):
#   find GO biological processes enriched in both samples.
#   GREAT = Genomic Regions Enrichment of Annotations Tool (enrichment over genomic regions).
#
# [Position in the workflow]
#   DiffBind report → [05 beds] → great.stanford.edu (manual upload, export tables)
#                → [05 common] → shared pathway table and dot plot
#
# [Two modes]
#   beds    input: DiffBind report csv (seqnames, start, end, Fold=log2)
#           output: <prefix>_up_1.5fold.bed and _down_1.5fold.bed
#   common  input: GREAT export tables of two samples
#           output: table of terms with HyperFdrQ < 0.05 in both, and a dot plot
#
# [Steps]
#   Step 0  load packages, determine mode
#   Step A  beds: split up/down peaks by fold change
#   Step B  common: read GREAT tables, take shared significant terms, plot
#
# [Definitions]  Up peaks = at least 1.5-fold increase. The method text does not say whether an FDR filter
#   preceded the 1.5-fold cut, so --fdr defaults to 1 (no filter). Down peaks were also run; GREAT found nothing.
#
# [Usage]
#   Rscript 05_great_input_and_common_terms.R beds   <diffbind_report.csv> <out_prefix> [--fdr 1]
#   Rscript 05_great_input_and_common_terms.R common <great_A.tsv> <great_B.tsv> <out_prefix> [labelA labelB]
#
# [Source] "Figure legends and methods_ChIP_ seq_James_by_ZG.docx": FastQC 0.11.4 /
#   MultiQC 1.7 → BWA 0.7.17 (SE, hg38) → MACS2 2.1.1 (against mock) → DiffBind 1.20 →
#   ChIPQC 1.18.2 → goldmine 1.0 → GREAT
# =============================================================================


# Step 0 · Load packages and mode ----------------------------------------------

suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
})

a <- commandArgs(TRUE)
mode <- a[1]

if (mode == "beds") {

  # Step A · Build GREAT input BED ---------------------------------------------

  d <- fread(a[2])
  out <- a[3]
  fdr <- if ("--fdr" %in% a) as.numeric(a[which(a == "--fdr") + 1]) else 1
  if (fdr < 1) d <- d[FDR < fdr]
  lf <- log2(1.5)                                   # The Fold column is log2

  for (dir in c("up", "down")) {
    s <- if (dir == "up") d[Fold >= lf] else d[Fold <= -lf]
    fwrite(s[, .(seqnames, start = start - 1L, end, name = paste0("peak", seq_len(.N)), score = round(Fold, 3))],
           sprintf("%s_%s_1.5fold.bed", out, dir), sep = "\t", col.names = FALSE)   # DiffBind 1-based → BED 0-based
    message(sprintf("%s: %d peaks (|log2 Fold| >= %.3f)", dir, nrow(s), lf))
  }

} else if (mode == "common") {

  # Step B · Terms enriched in both samples ------------------------------------

  # Read a GREAT export: lines starting with '#' are comments, but the header itself may start with '# ' too
  rd <- function(f) {
    L <- readLines(f)
    h <- grep("HyperFdrQ", L)[1]                    # The line containing HyperFdrQ is the header
    stopifnot(!is.na(h))
    fread(text = c(sub("^# ?", "", L[h]), L[(h + 1):length(L)][!grepl("^#", L[(h + 1):length(L)])]), sep = "\t")
  }
  A <- rd(a[2])
  B <- rd(a[3])
  out <- a[4]
  la <- if (length(a) >= 6) a[5] else "A"           # Sample labels
  lb <- if (length(a) >= 6) a[6] else "B"

  # Match by term ID / description; carry fold enrichment columns if present
  key <- intersect(c("ID", "Desc"), names(A))
  m <- merge(A[, c(key, "HyperFdrQ", "HyperFoldEnrich"[("HyperFoldEnrich" %in% names(A))], "RegionFoldEnrich"[("RegionFoldEnrich" %in% names(A))]), with = FALSE],
             B[, c(key, "HyperFdrQ"), with = FALSE], by = key, suffixes = paste0("_", c(la, lb)))
  m <- m[get(paste0("HyperFdrQ_", la)) < 0.05 & get(paste0("HyperFdrQ_", lb)) < 0.05]   # Significant in both
  setorderv(m, paste0("HyperFdrQ_", la))
  fwrite(m, paste0(out, "_common_terms_HyperFdrQ0.05.csv"))
  message(sprintf("terms: %s %d, %s %d, common (HyperFdrQ < 0.05 in both) %d", la, nrow(A), lb, nrow(B), nrow(m)))

  # Dot plot: dot size and color both show -log10(q)
  if (nrow(m)) {
    lg <- melt(m[, c("Desc", paste0("HyperFdrQ_", c(la, lb))), with = FALSE], id.vars = "Desc", variable.name = "sample", value.name = "q")
    lg[, sample := sub("^HyperFdrQ_", "", sample)]
    lg[, Desc := factor(Desc, levels = rev(unique(m$Desc)))]
    g <- ggplot(lg, aes(sample, Desc, size = -log10(q), colour = -log10(q))) +
      geom_point() +
      theme_bw() +
      labs(x = NULL, y = NULL, title = "GO BP terms with GREAT HyperFdrQ < 0.05 in both samples")
    ggsave(paste0(out, "_common_terms.pdf"), g, width = 8, height = 0.22 * nrow(m) + 2, limitsize = FALSE)
  }

} else stop("mode must be beds or common")
