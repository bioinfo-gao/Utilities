#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 03  --  consensus peaks → counts → PCA → DESeq2 → annotation → HOMER commands
# =============================================================================
#
# [Goal]
#   ChIP-seq downstream done by ZG for the Leclerc AMPK project (2020-02 to 03, written up 2021-12-28).
#   The ATAC-seq of Moro et al. used the same logic.
#
# [Position in the workflow]
#   01b (BAM + peaks) → [03 this script] → run_homer.sh (run by hand for motif enrichment)
#
# [Input] positional arguments
#   $1  samples.csv       sample, bam, peaks, group
#   $2  comparisons.csv   name, treat, base (base is the denominator)
#   $3  output directory
#   $4  optional BED of gene TSS (chr start end gene) to annotate the nearest gene
#   $5  optional paired=TRUE/FALSE (default FALSE)
#
# [Output]
#   common_peak_raw_counts.csv / _normalized_counts.csv
#   PCA_all_samples.pdf
#   background_all_common_peaks.bed
#   Per comparison <name>_NORMALIZED_FDR.csv, <name>_significant_peaks.bed
#   comparison_summary.csv, run_homer.sh
#
# [Steps]
#   Step 1  read sample sheet
#   Step 2  merge overlapping peaks into consensus peaks
#   Step 3  count each BAM on consensus peaks, normalize
#   Step 4  PCA
#   Step 5  (optional) nearest-gene annotation
#   Step 6  per comparison
#   Step 7  summarize and write HOMER commands
#
# [Significance rule]
#   Both groups >= 2 replicates   DESeq2 padj < 0.05
#   Either group < 2 replicates   no dispersion estimate, fold change only; use Abs_FoldChange >= 2 and
#                        reads >= 10 -- this is my placeholder rule; the thresholds used then were not recorded
#
# [Columns explained to the PI]  (2020-02-11)  FoldChange = treatment/baseline (in "A-vs-B" the latter is baseline);
#   Abs_FoldChange writes 0.5 as 2-fold in the other direction.
#
# [Usage]
#   Rscript 03_consensus_peaks_deseq2_homer.R samples.csv comparisons.csv out [genes_tss.bed] [paired]
#
# [Source] Report "Guy-ChipSeq-2021-12-28-1.docx" section 5; emails 2020-02-10/11, 2020-03-13.
#   Report text: overlapping peaks take the larger merged region; summarizeOverlaps counting; PCA; DESeq2, 12 comparisons;
#   goldmine annotation; HOMER 4.10 default parameters with all peaks as background.
# =============================================================================


suppressPackageStartupMessages({
  library(GenomicRanges)       # Peak interval operations
  library(GenomicAlignments)   # summarizeOverlaps
  library(Rsamtools)           # BamFileList
  library(DESeq2)
})


# Step 1 · Arguments and sample sheet ------------------------------------------

a <- commandArgs(TRUE)
ss <- read.csv(a[1], stringsAsFactors = FALSE)
cmp <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
tss_bed <- if (length(a) >= 4 && nzchar(a[4]) && a[4] != "NA") a[4] else NA
paired <- length(a) >= 5 && toupper(a[5]) == "TRUE"
dir.create(out, showWarnings = FALSE, recursive = TRUE)


# Step 2 · Consensus peaks -----------------------------------------------------

# Read the first three BED columns; BED is 0-based, GRanges is 1-based, so start +1
read_peaks <- function(f) {
  x <- read.table(f, sep = "\t", stringsAsFactors = FALSE)[, 1:3]
  GRanges(x[, 1], IRanges(x[, 2] + 1, x[, 3]))
}
all_pk <- do.call(c, lapply(unique(ss$peaks[!is.na(ss$peaks) & ss$peaks != ""]), read_peaks))
common <- reduce(all_pk)                                   # Overlapping peaks are merged into one region spanning them
names(common) <- sprintf("%s:%d-%d", seqnames(common), start(common), end(common))
message(sprintf("peaks in: %d ; common peaks: %d", length(all_pk), length(common)))


# Step 3 · Counting and normalization ------------------------------------------

se <- summarizeOverlaps(common, BamFileList(ss$bam), mode = "Union", ignore.strand = TRUE, singleEnd = !paired, fragments = FALSE)
cnt <- assay(se)
colnames(cnt) <- ss$sample
write.csv(cnt, file.path(out, "common_peak_raw_counts.csv"))

cd <- data.frame(row.names = ss$sample, group = factor(ss$group))
dds_all <- estimateSizeFactors(DESeqDataSetFromMatrix(cnt, cd, ~ 1))
norm <- counts(dds_all, normalized = TRUE)                 # Size-factor normalization
write.csv(norm, file.path(out, "common_peak_normalized_counts.csv"))


# Step 4 · PCA -----------------------------------------------------------------
# With fewer than 1000 peaks vst() cannot subsample; use the full version

vs <- if (nrow(cnt) >= 1000) vst(dds_all, blind = TRUE) else varianceStabilizingTransformation(dds_all, blind = TRUE)
pc <- prcomp(t(assay(vs)))
ve <- round(100 * pc$sdev^2 / sum(pc$sdev^2), 1)
pdf(file.path(out, "PCA_all_samples.pdf"), 7, 6)
plot(pc$x[, 1], pc$x[, 2], col = as.integer(cd$group), pch = 19, xlab = paste0("PC1 (", ve[1], "%)"), ylab = paste0("PC2 (", ve[2], "%)"))
text(pc$x[, 1], pc$x[, 2], rownames(pc$x), pos = 3, cex = 0.6)
dev.off()


# Step 5 · Nearest-gene annotation (optional) ----------------------------------

anno <- NULL
if (!is.na(tss_bed)) {                                      # bed: chr start end gene [score strand]
  t <- read.table(tss_bed, sep = "\t", stringsAsFactors = FALSE)
  tg <- GRanges(t[, 1], IRanges(t[, 2] + 1, t[, 3]), gene = t[, 4])
  d <- distanceToNearest(common, tg, ignore.strand = TRUE)
  anno <- data.frame(peak = names(common)[queryHits(d)], nearest_gene = tg$gene[subjectHits(d)], distance_to_TSS = mcols(d)$distance)
}

# GRanges → BED6 (start back to 0-based)
gr2bed <- function(g, f)
  write.table(data.frame(seqnames(g), start(g) - 1, end(g), names(g), 0, "+"), f, sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
gr2bed(common, file.path(out, "background_all_common_peaks.bed"))      # HOMER background


# Step 6 · Per comparison ------------------------------------------------------

summ <- list()
for (i in seq_len(nrow(cmp))) {
  tr <- cmp$treat[i]
  bs <- cmp$base[i]
  nm <- cmp$name[i]
  keep <- ss$group %in% c(tr, bs)
  sub <- ss[keep, ]
  n_t <- sum(sub$group == tr)
  n_b <- sum(sub$group == bs)

  # 6a. Fold change from normalized means first (+1 avoids division by zero); final result when no replicates
  nrm <- norm[, sub$sample, drop = FALSE]
  fc <- (rowMeans(nrm[, sub$group == tr, drop = FALSE]) + 1) / (rowMeans(nrm[, sub$group == bs, drop = FALSE]) + 1)
  res <- data.frame(peak = rownames(nrm), nrm, FoldChange = fc, Abs_FoldChange = ifelse(fc >= 1, fc, 1 / fc),
                    log2FoldChange = log2(fc), pvalue = NA_real_, padj = NA_real_, check.names = FALSE)

  # 6b. With replicates, overwrite with DESeq2 estimates
  if (n_t >= 2 && n_b >= 2) {
    dd <- DESeqDataSetFromMatrix(cnt[, sub$sample], data.frame(row.names = sub$sample, group = factor(sub$group, c(bs, tr))), ~ group)
    dd <- DESeq(dd, quiet = TRUE)
    r <- results(dd, contrast = c("group", tr, bs))
    res$log2FoldChange <- r$log2FoldChange
    res$FoldChange <- 2^r$log2FoldChange
    res$Abs_FoldChange <- ifelse(res$FoldChange >= 1, res$FoldChange, 1 / res$FoldChange)
    res$pvalue <- r$pvalue
    res$padj <- r$padj
    sig <- !is.na(res$padj) & res$padj < 0.05
  } else {
    message(nm, ": ", n_t, " vs ", n_b, " replicates -> fold change only, no p-values")
    sig <- res$Abs_FoldChange >= 2 & rowSums(nrm) >= 10
  }

  # 6c. Write result table and BED of significant peaks
  if (!is.null(anno)) res <- merge(res, anno, by = "peak", all.x = TRUE, sort = FALSE)
  res <- res[order(res$padj, -res$Abs_FoldChange), ]
  write.csv(res, file.path(out, paste0(nm, "_NORMALIZED_FDR.csv")), row.names = FALSE)
  sg <- common[names(common) %in% rownames(nrm)[sig]]
  gr2bed(sg, file.path(out, paste0(nm, "_significant_peaks.bed")))

  summ[[nm]] <- data.frame(comparison = nm, n_treat = n_t, n_base = n_b, tested = nrow(res), significant = sum(sig),
                           rule = if (n_t >= 2 && n_b >= 2) "DESeq2 padj<0.05" else "Abs_FoldChange>=2 & >=10 reads (no replicates)")
}


# Step 7 · Summary and HOMER commands ------------------------------------------

s <- do.call(rbind, summ)
write.csv(s, file.path(out, "comparison_summary.csv"), row.names = FALSE)
print(s)

cat("# HOMER 4.10, default settings (-size 200), all common peaks as background:\n",
    sprintf("findMotifsGenome.pl %s/%s_significant_peaks.bed hg38 %s/homer_%s -bg %s/background_all_common_peaks.bed -p 8\n",
            out, s$comparison, out, s$comparison, out), sep = "", file = file.path(out, "run_homer.sh"))
