#!/usr/bin/env Rscript
# GREAT step of the p53 ChIP-seq analysis (CP-A cells, ABS vs ABS + 2-HOBA; methods written by ZG, 2022-12, for C. Gokulan).
# Evidence: original_recovered/10_*/c_*/"Figure legends and methods_ChIP_ seq_James_by_ZG.docx":
#   FastQC 0.11.4 / MultiQC 1.7 -> BWA 0.7.17 (single end, hg38 UCSC) -> MACS2 2.1.1 vs mock input -> DiffBind 1.20 ->
#   ChIPQC 1.18.2 -> goldmine 1.0;  "bed files from up-regulated peaks (at least 1.5-fold increase) were used as inputs for
#   GREAT online tool for GO Biological Process"; "common pathways with the HyperFdrQ value in both samples less than 0.05
#   were obtained for plotting"; down-regulated peaks (>= 1.5-fold reduction) -> GREAT -> no enrichment.
# GREAT itself is a web tool (great.stanford.edu) -> this script does the two local steps around it:
#   beds   : DiffBind report (seqnames, start, end, Fold = log2) -> up / down beds at |Fold| >= log2(1.5)
#   common : two GREAT table exports -> terms with HyperFdrQ < 0.05 in both -> table + dot plot
# Whether an FDR cut was applied to the DiffBind peaks before the 1.5-fold cut is not written -> --fdr (default 1 = none).
# Usage: Rscript 05_... beds   <diffbind_report.csv> <out_prefix> [--fdr 1]
#        Rscript 05_... common <great_sampleA.tsv> <great_sampleB.tsv> <out_prefix> [labelA labelB]
suppressPackageStartupMessages({library(data.table); library(ggplot2)})
a <- commandArgs(TRUE); mode <- a[1]
if (mode == "beds") {
  d <- fread(a[2]); out <- a[3]; fdr <- if ("--fdr" %in% a) as.numeric(a[which(a == "--fdr") + 1]) else 1
  if (fdr < 1) d <- d[FDR < fdr]
  lf <- log2(1.5)
  for (dir in c("up", "down")) {
    s <- if (dir == "up") d[Fold >= lf] else d[Fold <= -lf]
    fwrite(s[, .(seqnames, start = start - 1L, end, name = paste0("peak", seq_len(.N)), score = round(Fold, 3))],
           sprintf("%s_%s_1.5fold.bed", out, dir), sep = "\t", col.names = FALSE)   # DiffBind 1-based -> BED 0-based
    message(sprintf("%s: %d peaks (|log2 Fold| >= %.3f)", dir, nrow(s), lf))
  }
} else if (mode == "common") {
  rd <- function(f) {                       # GREAT export: '#' comment lines, header line starts with '# Ontology' or 'Ontology'
    L <- readLines(f); h <- grep("HyperFdrQ", L)[1]; stopifnot(!is.na(h))
    fread(text = c(sub("^# ?", "", L[h]), L[(h + 1):length(L)][!grepl("^#", L[(h + 1):length(L)])]), sep = "\t")
  }
  A <- rd(a[2]); B <- rd(a[3]); out <- a[4]; la <- if (length(a) >= 6) a[5] else "A"; lb <- if (length(a) >= 6) a[6] else "B"
  key <- intersect(c("ID", "Desc"), names(A))
  m <- merge(A[, c(key, "HyperFdrQ", "HyperFoldEnrich"[("HyperFoldEnrich" %in% names(A))], "RegionFoldEnrich"[("RegionFoldEnrich" %in% names(A))]), with = FALSE],
             B[, c(key, "HyperFdrQ"), with = FALSE], by = key, suffixes = paste0("_", c(la, lb)))
  m <- m[get(paste0("HyperFdrQ_", la)) < 0.05 & get(paste0("HyperFdrQ_", lb)) < 0.05]
  setorderv(m, paste0("HyperFdrQ_", la)); fwrite(m, paste0(out, "_common_terms_HyperFdrQ0.05.csv"))
  message(sprintf("terms: %s %d, %s %d, common (HyperFdrQ < 0.05 in both) %d", la, nrow(A), lb, nrow(B), nrow(m)))
  if (nrow(m)) {
    lg <- melt(m[, c("Desc", paste0("HyperFdrQ_", c(la, lb))), with = FALSE], id.vars = "Desc", variable.name = "sample", value.name = "q")
    lg[, sample := sub("^HyperFdrQ_", "", sample)]; lg[, Desc := factor(Desc, levels = rev(unique(m$Desc)))]
    g <- ggplot(lg, aes(sample, Desc, size = -log10(q), colour = -log10(q))) + geom_point() + theme_bw() +
      labs(x = NULL, y = NULL, title = "GO BP terms with GREAT HyperFdrQ < 0.05 in both samples")
    ggsave(paste0(out, "_common_terms.pdf"), g, width = 8, height = 0.22 * nrow(m) + 2, limitsize = FALSE)
  }
} else stop("mode must be beds or common")
