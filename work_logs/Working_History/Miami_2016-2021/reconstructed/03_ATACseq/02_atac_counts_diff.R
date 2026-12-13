#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 02  --  峰计数 → 样本相关性 → 两两差异可及性 → 注释
# =============================================================================
#
# 【目标】  找不同条件/时间点之间染色质可及性有变化的峰
#
# 【在流程中的位置】
#   01（BAM、peaks）+ 合并峰集（可用 03 脚本的结果） → 【02 本脚本】
#   → 04_atac_rnaseq_integration.R
#
# 【输入】 位置参数
#   $1  union_peaks.bed
#   $2  sample_sheet.csv   sample, bam, condition, stage
#   $3  输出目录
#   $4  可选 基因组，默认 mm10（或 hg38）
#
# 【输出】
#   peak_counts.csv           峰 x 样本 计数
#   sample_correlation.pdf    样本相关性热图
#   DA_<组>_vs_<组>.csv       每对组合的差异峰（DA = differential accessibility）
#
# 【步骤】
#   步骤 1  读入，BED 转成 featureCounts 的 SAF 格式
#   步骤 2  计数
#   步骤 3  DESeq2、VST、相关性热图
#   步骤 4  峰注释
#   步骤 5  所有组两两比较
#
# 【口径】
#   分组 = condition_stage
#   启动子 = TSS 上游 1 kb（goldmine 默认值，PI 要求写进 Methods）
#   差异峰 = padj < 0.05 且 |log2FC| > 0.58
#
# 【后续】  论文里还做了启动子 ATAC log2FC 与 RNA log2FC 的合并，见
#   original_recovered/04_* 的 AtacSeq.R（mergeRnaSeqAtacSeq 等函数）
#
# 【用法】
#   Rscript 02_atac_counts_diff.R union_peaks.bed sample_sheet.csv out mm10
#
# 【来源】 AtacSeq.R（getCount / makeCountTable3 / get.DE.pvalue.* / makeHeatMap2 /
#          AnntationUsingChipSeeker）与 2020 年邮件
# =============================================================================


suppressPackageStartupMessages({
  library(Rsubread)        # featureCounts
  library(DESeq2)          # 差异分析
  library(pheatmap)        # 热图
  library(ChIPseeker)      # 峰注释
  library(GenomicRanges)
})


# 步骤 1 · 参数与峰集 ----------------------------------------------------------

a <- commandArgs(TRUE)
peaks <- read.table(a[1])[, 1:3]
ss <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
genome <- ifelse(length(a) >= 4, a[4], "mm10")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# SAF 是 1-based，BED 起点 +1
saf <- data.frame(GeneID = paste(peaks[, 1], peaks[, 2], peaks[, 3], sep = "_"), Chr = peaks[, 1], Start = peaks[, 2] + 1, End = peaks[, 3], Strand = "+")


# 步骤 2 · 计数 ----------------------------------------------------------------

fc <- featureCounts(ss$bam, annot.ext = saf, isPairedEnd = TRUE, read2pos = 5, nthreads = 8)   # read2pos=5: 只用读段 5' 端 = Tn5 切点
cnt <- fc$counts
colnames(cnt) <- ss$sample
write.csv(cnt, file.path(out, "peak_counts.csv"))


# 步骤 3 · 归一化与样本相关性 --------------------------------------------------

ss$group <- factor(paste(ss$condition, ss$stage, sep = "_"))
dds <- DESeq(DESeqDataSetFromMatrix(cnt, data.frame(ss, row.names = ss$sample), ~ group))
vsd <- assay(vst(dds, blind = TRUE))
pheatmap(cor(vsd), display_numbers = TRUE, number_format = "%.2f", filename = file.path(out, "sample_correlation.pdf"))


# 步骤 4 · 峰注释 --------------------------------------------------------------

txdb <- switch(genome, mm10 = TxDb.Mmusculus.UCSC.mm10.knownGene::TxDb.Mmusculus.UCSC.mm10.knownGene,
               hg38 = TxDb.Hsapiens.UCSC.hg38.knownGene::TxDb.Hsapiens.UCSC.hg38.knownGene)
gr <- GRanges(peaks[, 1], IRanges(peaks[, 2] + 1, peaks[, 3]), name = saf$GeneID)     # name 用来和计数结果对接
an <- as.data.frame(annotatePeak(gr, TxDb = txdb, tssRegion = c(-1000, 0)))           # 启动子 = TSS 上游 1 kb


# 步骤 5 · 两两比较 ------------------------------------------------------------
# 水平顺序靠后的组作处理组：contrast = lv[j] vs lv[i]

lv <- levels(ss$group)
for (i in seq_along(lv)) for (j in seq_along(lv)) if (i < j) {
  r <- as.data.frame(results(dds, contrast = c("group", lv[j], lv[i])))
  r$peak <- rownames(r)
  r <- merge(r, an, by.x = "peak", by.y = "name", all.x = TRUE)
  r$sig <- !is.na(r$padj) & r$padj < 0.05 & abs(r$log2FoldChange) > 0.58
  write.csv(r[order(r$padj), ], file.path(out, paste0("DA_", lv[j], "_vs_", lv[i], ".csv")), row.names = FALSE)
  message(sprintf("%s vs %s: %d differential peaks", lv[j], lv[i], sum(r$sig)))
}
