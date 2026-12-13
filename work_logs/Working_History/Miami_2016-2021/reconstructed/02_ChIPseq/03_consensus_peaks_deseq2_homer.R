#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 03  --  共同峰 → 计数 → PCA → DESeq2 → 注释 → 生成 HOMER 命令
# =============================================================================
#
# 【目标】
#   ZG 为 Leclerc AMPK 项目做的 ChIP-seq 下游（2020-02 至 03，2021-12-28 成文）。
#   Moro et al. 的 ATAC-seq 用的是同一套逻辑。
#
# 【在流程中的位置】
#   01b（BAM + peaks） → 【03 本脚本】 → run_homer.sh（手动执行做 motif 富集）
#
# 【输入】 位置参数
#   $1  samples.csv       sample, bam, peaks, group
#   $2  comparisons.csv   name, treat, base（base 是分母）
#   $3  输出目录
#   $4  可选 基因 TSS 的 BED（chr start end gene），用来注释最近基因
#   $5  可选 paired=TRUE/FALSE（默认 FALSE）
#
# 【输出】
#   common_peak_raw_counts.csv / _normalized_counts.csv
#   PCA_all_samples.pdf
#   background_all_common_peaks.bed
#   每个比较 <name>_NORMALIZED_FDR.csv、<name>_significant_peaks.bed
#   comparison_summary.csv、run_homer.sh
#
# 【步骤】
#   步骤 1  读样本表
#   步骤 2  合并重叠峰得到共同峰
#   步骤 3  每个 BAM 在共同峰上计数、归一化
#   步骤 4  PCA
#   步骤 5  （可选）最近基因注释
#   步骤 6  逐个比较
#   步骤 7  汇总并写 HOMER 命令
#
# 【显著性规则】
#   两组都 >= 2 个重复   DESeq2 padj < 0.05
#   任一组 < 2 个重复    没有离散度可估，只给倍数；用 Abs_FoldChange >= 2 且
#                        读段 >= 10 —— 这条是我的占位规则，当年阈值没有记录
#
# 【给 PI 解释过的列】（2020-02-11）  FoldChange = 处理/基线（"A-vs-B" 里后者是基线）；
#   Abs_FoldChange 把 0.5 写成另一方向的 2 倍。
#
# 【用法】
#   Rscript 03_consensus_peaks_deseq2_homer.R samples.csv comparisons.csv out [genes_tss.bed] [paired]
#
# 【来源】 报告 "Guy-ChipSeq-2021-12-28-1.docx" 第 5 节；邮件 2020-02-10/11、2020-03-13。
#   报告原文：重叠的峰取较大的合并区域；summarizeOverlaps 计数；PCA；DESeq2 12 个比较；
#   goldmine 注释；HOMER 4.10 默认参数，全部峰作背景。
# =============================================================================


suppressPackageStartupMessages({
  library(GenomicRanges)       # 峰区间运算
  library(GenomicAlignments)   # summarizeOverlaps
  library(Rsamtools)           # BamFileList
  library(DESeq2)
})


# 步骤 1 · 参数与样本表 --------------------------------------------------------

a <- commandArgs(TRUE)
ss <- read.csv(a[1], stringsAsFactors = FALSE)
cmp <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
tss_bed <- if (length(a) >= 4 && nzchar(a[4]) && a[4] != "NA") a[4] else NA
paired <- length(a) >= 5 && toupper(a[5]) == "TRUE"
dir.create(out, showWarnings = FALSE, recursive = TRUE)


# 步骤 2 · 共同峰 --------------------------------------------------------------

# 读 BED 前三列；BED 是 0-based，GRanges 是 1-based，所以起点 +1
read_peaks <- function(f) {
  x <- read.table(f, sep = "\t", stringsAsFactors = FALSE)[, 1:3]
  GRanges(x[, 1], IRanges(x[, 2] + 1, x[, 3]))
}
all_pk <- do.call(c, lapply(unique(ss$peaks[!is.na(ss$peaks) & ss$peaks != ""]), read_peaks))
common <- reduce(all_pk)                                   # 互相重叠的峰并成一个跨越它们的区域
names(common) <- sprintf("%s:%d-%d", seqnames(common), start(common), end(common))
message(sprintf("peaks in: %d ; common peaks: %d", length(all_pk), length(common)))


# 步骤 3 · 计数与归一化 --------------------------------------------------------

se <- summarizeOverlaps(common, BamFileList(ss$bam), mode = "Union", ignore.strand = TRUE, singleEnd = !paired, fragments = FALSE)
cnt <- assay(se)
colnames(cnt) <- ss$sample
write.csv(cnt, file.path(out, "common_peak_raw_counts.csv"))

cd <- data.frame(row.names = ss$sample, group = factor(ss$group))
dds_all <- estimateSizeFactors(DESeqDataSetFromMatrix(cnt, cd, ~ 1))
norm <- counts(dds_all, normalized = TRUE)                 # size factor 归一化
write.csv(norm, file.path(out, "common_peak_normalized_counts.csv"))


# 步骤 4 · PCA -----------------------------------------------------------------
# 峰少于 1000 时 vst() 抽样不够，改用完整版

vs <- if (nrow(cnt) >= 1000) vst(dds_all, blind = TRUE) else varianceStabilizingTransformation(dds_all, blind = TRUE)
pc <- prcomp(t(assay(vs)))
ve <- round(100 * pc$sdev^2 / sum(pc$sdev^2), 1)
pdf(file.path(out, "PCA_all_samples.pdf"), 7, 6)
plot(pc$x[, 1], pc$x[, 2], col = as.integer(cd$group), pch = 19, xlab = paste0("PC1 (", ve[1], "%)"), ylab = paste0("PC2 (", ve[2], "%)"))
text(pc$x[, 1], pc$x[, 2], rownames(pc$x), pos = 3, cex = 0.6)
dev.off()


# 步骤 5 · 最近基因注释（可选） ------------------------------------------------

anno <- NULL
if (!is.na(tss_bed)) {                                      # bed: chr start end gene [score strand]
  t <- read.table(tss_bed, sep = "\t", stringsAsFactors = FALSE)
  tg <- GRanges(t[, 1], IRanges(t[, 2] + 1, t[, 3]), gene = t[, 4])
  d <- distanceToNearest(common, tg, ignore.strand = TRUE)
  anno <- data.frame(peak = names(common)[queryHits(d)], nearest_gene = tg$gene[subjectHits(d)], distance_to_TSS = mcols(d)$distance)
}

# GRanges → BED6（起点减回 0-based）
gr2bed <- function(g, f)
  write.table(data.frame(seqnames(g), start(g) - 1, end(g), names(g), 0, "+"), f, sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
gr2bed(common, file.path(out, "background_all_common_peaks.bed"))      # HOMER 背景


# 步骤 6 · 逐个比较 ------------------------------------------------------------

summ <- list()
for (i in seq_len(nrow(cmp))) {
  tr <- cmp$treat[i]
  bs <- cmp$base[i]
  nm <- cmp$name[i]
  keep <- ss$group %in% c(tr, bs)
  sub <- ss[keep, ]
  n_t <- sum(sub$group == tr)
  n_b <- sum(sub$group == bs)

  # 6a. 先按归一化均值算倍数（+1 避免除零），无重复时这就是最终结果
  nrm <- norm[, sub$sample, drop = FALSE]
  fc <- (rowMeans(nrm[, sub$group == tr, drop = FALSE]) + 1) / (rowMeans(nrm[, sub$group == bs, drop = FALSE]) + 1)
  res <- data.frame(peak = rownames(nrm), nrm, FoldChange = fc, Abs_FoldChange = ifelse(fc >= 1, fc, 1 / fc),
                    log2FoldChange = log2(fc), pvalue = NA_real_, padj = NA_real_, check.names = FALSE)

  # 6b. 有重复时用 DESeq2 的估计覆盖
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

  # 6c. 写结果表与显著峰 BED
  if (!is.null(anno)) res <- merge(res, anno, by = "peak", all.x = TRUE, sort = FALSE)
  res <- res[order(res$padj, -res$Abs_FoldChange), ]
  write.csv(res, file.path(out, paste0(nm, "_NORMALIZED_FDR.csv")), row.names = FALSE)
  sg <- common[names(common) %in% rownames(nrm)[sig]]
  gr2bed(sg, file.path(out, paste0(nm, "_significant_peaks.bed")))

  summ[[nm]] <- data.frame(comparison = nm, n_treat = n_t, n_base = n_b, tested = nrow(res), significant = sum(sig),
                           rule = if (n_t >= 2 && n_b >= 2) "DESeq2 padj<0.05" else "Abs_FoldChange>=2 & >=10 reads (no replicates)")
}


# 步骤 7 · 汇总与 HOMER 命令 ---------------------------------------------------

s <- do.call(rbind, summ)
write.csv(s, file.path(out, "comparison_summary.csv"), row.names = FALSE)
print(s)

cat("# HOMER 4.10, default settings (-size 200), all common peaks as background:\n",
    sprintf("findMotifsGenome.pl %s/%s_significant_peaks.bed hg38 %s/homer_%s -bg %s/background_all_common_peaks.bed -p 8\n",
            out, s$comparison, out, s$comparison, out), sep = "", file = file.path(out, "run_homer.sh"))
