#!/usr/bin/env Rscript
# Peak x sample counts, sample correlation, DESeq2 contrasts, annotation; reconstructed from AtacSeq.R
# (getCount / makeCountTable3 / get.DE.pvalue.* / makeHeatMap2 / AnntationUsingChipSeeker) and the 2020 e-mails
# (correlation matrices with/without mIL-2_72h and 16h samples; promoter = TSS upstream 1 kb, goldmine default, at the PI's request
# to be stated in Methods; thresholds padj < 0.05 and |log2FC| > 0.58 as in makeHeatMap2(...,0.05,0.58)).
# Usage: Rscript 02_... <union_peaks.bed> <sample_sheet.csv: sample,bam,condition,stage> <out_dir> [genome=mm10]
suppressPackageStartupMessages({library(Rsubread); library(DESeq2); library(pheatmap); library(ChIPseeker); library(GenomicRanges)})
a <- commandArgs(TRUE); peaks <- read.table(a[1])[, 1:3]; ss <- read.csv(a[2], stringsAsFactors = FALSE); out <- a[3]
genome <- ifelse(length(a) >= 4, a[4], "mm10"); dir.create(out, showWarnings = FALSE, recursive = TRUE)
saf <- data.frame(GeneID = paste(peaks[, 1], peaks[, 2], peaks[, 3], sep = "_"), Chr = peaks[, 1], Start = peaks[, 2] + 1, End = peaks[, 3], Strand = "+")
fc <- featureCounts(ss$bam, annot.ext = saf, isPairedEnd = TRUE, read2pos = 5, nthreads = 8)   # read 5' end = Tn5 cut site
cnt <- fc$counts; colnames(cnt) <- ss$sample; write.csv(cnt, file.path(out, "peak_counts.csv"))
ss$group <- factor(paste(ss$condition, ss$stage, sep = "_"))
dds <- DESeq(DESeqDataSetFromMatrix(cnt, data.frame(ss, row.names = ss$sample), ~ group))
vsd <- assay(vst(dds, blind = TRUE))
pheatmap(cor(vsd), display_numbers = TRUE, number_format = "%.2f", filename = file.path(out, "sample_correlation.pdf"))
txdb <- switch(genome, mm10 = TxDb.Mmusculus.UCSC.mm10.knownGene::TxDb.Mmusculus.UCSC.mm10.knownGene,
               hg38 = TxDb.Hsapiens.UCSC.hg38.knownGene::TxDb.Hsapiens.UCSC.hg38.knownGene)
gr <- GRanges(peaks[, 1], IRanges(peaks[, 2] + 1, peaks[, 3]), name = saf$GeneID)
an <- as.data.frame(annotatePeak(gr, TxDb = txdb, tssRegion = c(-1000, 0)))   # promoter = 1 kb upstream of TSS
lv <- levels(ss$group)
for (i in seq_along(lv)) for (j in seq_along(lv)) if (i < j) {
  r <- as.data.frame(results(dds, contrast = c("group", lv[j], lv[i])))
  r$peak <- rownames(r); r <- merge(r, an, by.x = "peak", by.y = "name", all.x = TRUE)
  r$sig <- !is.na(r$padj) & r$padj < 0.05 & abs(r$log2FoldChange) > 0.58
  write.csv(r[order(r$padj), ], file.path(out, paste0("DA_", lv[j], "_vs_", lv[i], ".csv")), row.names = FALSE)
  message(sprintf("%s vs %s: %d differential peaks", lv[j], lv[i], sum(r$sig)))
}
# ATAC x RNA integration used in the paper work: merge gene-level ATAC promoter log2FC with RNA-seq log2FC (see AtacSeq.R
# mergeRnaSeqAtacSeq / compareAtacPvalueWithRnaSeqPvalue in original_recovered/04_*).
