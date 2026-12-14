#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 02  --  peak counts → sample correlation → pairwise differential accessibility → annotation
# =============================================================================
#
# [Goal]  Find peaks whose chromatin accessibility changes between conditions / time points
#
# [Position in the workflow]
#   01 (BAM, peaks) + merged peak set (can be the output of script 03) → [02 this script]
#   → 04_atac_rnaseq_integration.R
#
# [Input] positional arguments
#   $1  union_peaks.bed
#   $2  sample_sheet.csv   sample, bam, condition, stage
#   $3  output directory
#   $4  optional genome, default mm10 (or hg38)
#
# [Output]
#   peak_counts.csv           peak x sample counts
#   sample_correlation.pdf    sample correlation heatmap
#   DA_<group>_vs_<group>.csv       differential peaks for each pair (DA = differential accessibility)
#
# [Steps]
#   Step 1  read input, convert BED to featureCounts SAF format
#   Step 2  counting
#   Step 3  DESeq2, VST, correlation heatmap
#   Step 4  peak annotation
#   Step 5  all pairwise group comparisons
#
# [Definitions]
#   Group = condition_stage
#   Promoter = 1 kb upstream of TSS (goldmine default; the PI asked to state it in the Methods)
#   Differential peak = padj < 0.05 and |log2FC| > 0.58
#
# [Follow-up]  The paper also merged promoter ATAC log2FC with RNA log2FC; see
#   AtacSeq.R in original_recovered/04_* (functions such as mergeRnaSeqAtacSeq)
#
# [Usage]
#   Rscript 02_atac_counts_diff.R union_peaks.bed sample_sheet.csv out mm10
#
# [Source] AtacSeq.R (getCount / makeCountTable3 / get.DE.pvalue.* / makeHeatMap2 /
#          AnntationUsingChipSeeker) and 2020 emails
# =============================================================================


suppressPackageStartupMessages({
  library(Rsubread)        # featureCounts
  library(DESeq2)          # Differential analysis
  library(pheatmap)        # Heatmap
  library(ChIPseeker)      # Peak annotation
  library(GenomicRanges)
})


# Step 1 · Arguments and peak set ----------------------------------------------

a <- commandArgs(TRUE)
peaks <- read.table(a[1])[, 1:3]
ss <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
genome <- ifelse(length(a) >= 4, a[4], "mm10")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# SAF is 1-based; BED start +1
saf <- data.frame(GeneID = paste(peaks[, 1], peaks[, 2], peaks[, 3], sep = "_"), Chr = peaks[, 1], Start = peaks[, 2] + 1, End = peaks[, 3], Strand = "+")


# Step 2 · Counting ------------------------------------------------------------

fc <- featureCounts(ss$bam, annot.ext = saf, isPairedEnd = TRUE, read2pos = 5, nthreads = 8)   # read2pos=5: use only the 5' end of reads = Tn5 cut site
cnt <- fc$counts
colnames(cnt) <- ss$sample
write.csv(cnt, file.path(out, "peak_counts.csv"))


# Step 3 · Normalization and sample correlation --------------------------------

ss$group <- factor(paste(ss$condition, ss$stage, sep = "_"))
dds <- DESeq(DESeqDataSetFromMatrix(cnt, data.frame(ss, row.names = ss$sample), ~ group))
vsd <- assay(vst(dds, blind = TRUE))
pheatmap(cor(vsd), display_numbers = TRUE, number_format = "%.2f", filename = file.path(out, "sample_correlation.pdf"))


# Step 4 · Peak annotation -----------------------------------------------------

txdb <- switch(genome, mm10 = TxDb.Mmusculus.UCSC.mm10.knownGene::TxDb.Mmusculus.UCSC.mm10.knownGene,
               hg38 = TxDb.Hsapiens.UCSC.hg38.knownGene::TxDb.Hsapiens.UCSC.hg38.knownGene)
gr <- GRanges(peaks[, 1], IRanges(peaks[, 2] + 1, peaks[, 3]), name = saf$GeneID)     # name is used to join with the count results
an <- as.data.frame(annotatePeak(gr, TxDb = txdb, tssRegion = c(-1000, 0)))           # Promoter = 1 kb upstream of TSS


# Step 5 · Pairwise comparisons ------------------------------------------------
# The later level is the treatment: contrast = lv[j] vs lv[i]

lv <- levels(ss$group)
for (i in seq_along(lv)) for (j in seq_along(lv)) if (i < j) {
  r <- as.data.frame(results(dds, contrast = c("group", lv[j], lv[i])))
  r$peak <- rownames(r)
  r <- merge(r, an, by.x = "peak", by.y = "name", all.x = TRUE)
  r$sig <- !is.na(r$padj) & r$padj < 0.05 & abs(r$log2FoldChange) > 0.58
  write.csv(r[order(r$padj), ], file.path(out, paste0("DA_", lv[j], "_vs_", lv[i], ".csv")), row.names = FALSE)
  message(sprintf("%s vs %s: %d differential peaks", lv[j], lv[i], sum(r$sig)))
}
