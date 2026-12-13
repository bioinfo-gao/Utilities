#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 02  --  两组差异表达（DESeq2）+ PCA、火山图、热图、GSEA 排序表
# =============================================================================
#
# 【目标】
#   迈阿密核心平台项目的标准下游分析（#189 Miyoung Shin EZH2、#202 Picon-Ruiz、
#   IL-33 2020 等）。一次可给多个"处理:对照"比较。
#
# 【在流程中的位置】
#   01 的 Count/  →  【02 本脚本】  →  .rnk  →  03_gsea_preranked.sh / 05_fgsea
#                                  →  norm.data.vst.csv →  04（样本归属判定）
#
# 【输入】 位置参数
#   count_dir        featureCounts 目录；或一张 基因 x 样本 计数表（.tsv，首列基因 ID，
#                    如 2022 年 Biogen 用的 RSEM genes.expected_count.tsv，小数会取整）
#   sample_info.csv  列 ID（= 计数文件名）, TYPE（分组）；有协变量时加 TYPE1, TYPE2
#   out_dir
#   annotation.csv   首列 gene_id（加基因名等），没有填 NA
#   trt:ctrl ...     一个或多个比较
#
# 【输出】
#   norm.data.vst.csv                   VST 归一化矩阵
#   PCA2D.pdf
#   每个比较：<trt>_vs_<ctl>.csv / .rnk，volcano_*.pdf，heatmap_top_*.pdf
#
# 【步骤】
#   步骤 0  加载包、读参数
#   步骤 1  读计数与样本表，核对样本对齐
#   步骤 2  CPM 过滤、VST、PCA
#   步骤 3  逐个比较：DESeq2 → 结果表 → rnk → 火山图 → 热图
#
# 【口径】
#   表达过滤   CPM > 0.5 的样本数 > 2
#   离散度     用全部样本估计（pooled），不是只用当前比较的两组
#   协变量     样本表有 TYPE2 时设计为 ~ condition + type2
#   火山图着色  padj < 0.05 且 |log2FC| > 1
#
# 【用法】
#   Rscript 02_deseq2_two_group.R <count_dir> <sample_info.csv> <out_dir> <annotation.csv|NA> <trt:ctrl> [<trt:ctrl> ...]
#
# 【来源】 重建自 Differential_RNAseq_ZG1.Rmd（"ZG modified from James", 2017-11-18）；
#          火山图和 Wald 统计量 rnk 按邮件里的 Methods 补上。
# =============================================================================


# 步骤 0 · 加载包、读参数 ------------------------------------------------------

suppressPackageStartupMessages({
  library(DESeq2)      # 差异表达、VST
  library(edgeR)       # 只用 cpm() 做过滤
  library(ggplot2)     # PCA、火山图
  library(pheatmap)    # 热图
  library(ggrepel)     # 不重叠的样本名标签
})

a <- commandArgs(TRUE)
count_dir <- a[1]
info_f <- a[2]
out <- a[3]
anno_f <- a[4]
contrasts <- a[-(1:4)]          # 第 5 个参数起都是比较
dir.create(out, recursive = TRUE, showWarnings = FALSE)


# 步骤 1 · 读计数与样本表 ------------------------------------------------------

# 读一个 featureCounts 目录：每个样本一个文件，第 7 列是计数，按 Geneid 合并
merge_featureCount <- function(dir, pattern = "STAR_", drop = ".summary") {
  fs <- setdiff(grep(pattern, dir(dir), value = TRUE), grep(drop, dir(dir), value = TRUE, fixed = TRUE))
  tabs <- lapply(fs, function(f) {
    t <- read.table(file.path(dir, f), header = TRUE, comment.char = "#")
    setNames(t[, c(1, 7)], c("Geneid", f))              # 列名 = 文件名，须与样本表 ID 一致
  })
  m <- Reduce(function(x, y) merge(x, y, by = "Geneid", sort = FALSE), tabs)
  rownames(m) <- m$Geneid
  as.matrix(m[, -1, drop = FALSE])
}

# 读一张现成的计数矩阵：文字列（转录本清单等）忽略，小数取整
read_matrix <- function(f) {
  t <- read.delim(f, check.names = FALSE)
  num <- vapply(t[-1], is.numeric, TRUE)
  m <- round(as.matrix(t[-1][num]))
  rownames(m) <- t[[1]]
  storage.mode(m) <- "integer"
  m
}

raw <- if (dir.exists(count_dir)) merge_featureCount(count_dir) else read_matrix(count_dir)
info <- read.csv(info_f, stringsAsFactors = FALSE)
if (!dir.exists(count_dir)) raw <- raw[, colnames(raw) %in% info$ID, drop = FALSE]   # 矩阵里可能混有别的细胞类型

# 样本表按计数矩阵的列顺序重排，对不上就停（防止标签错位）
info <- info[match(colnames(raw), info$ID), ]
stopifnot(!anyNA(info$ID), ncol(raw) > 1)

anno <- if (!is.na(anno_f) && anno_f != "NA") read.csv(anno_f, stringsAsFactors = FALSE) else data.frame(gene_id = rownames(raw))


# 步骤 2 · 过滤、VST、PCA ------------------------------------------------------

keep <- rowSums(cpm(raw) > 0.5) > 2                       # 在 3 个以上样本中 CPM > 0.5
message(sprintf("CPM filter: %d -> %d genes", nrow(raw), sum(keep)))

vsd <- varianceStabilizingTransformation(raw[rowSums(raw) > 0, ])    # 只用于画图和展示
write.csv(merge(anno, vsd, by.x = "gene_id", by.y = "row.names", all.y = TRUE), file.path(out, "norm.data.vst.csv"), row.names = FALSE)

pc <- prcomp(t(vsd))
ve <- round(100 * pc$sdev^2 / sum(pc$sdev^2), 1)          # 各主成分解释的方差百分比
pd <- data.frame(pc$x[, 1:2], group = info$TYPE, sample = info$ID)
stopifnot(nrow(pd) == ncol(raw))                          # 每个样本都画出来了
g <- ggplot(pd, aes(PC1, PC2, colour = group)) +
  geom_point(size = 3) +
  geom_text_repel(aes(label = sample), size = 2.5) +
  labs(x = paste0("PC1 (", ve[1], "%)"), y = paste0("PC2 (", ve[2], "%)")) +
  theme_bw()
ggsave(file.path(out, "PCA2D.pdf"), g, width = 7, height = 5)


# 步骤 3 · 逐个比较 ------------------------------------------------------------

for (ct in contrasts) {
  tc <- strsplit(ct, ":")[[1]]
  trt <- tc[1]
  ctl <- tc[2]                                  # 对照组是分母

  # 3a. 设计矩阵。pooled dispersion：拟合时放入全部样本（2017-04-08 起的做法）
  covar <- "TYPE2" %in% names(info)
  cd <- data.frame(condition = factor(if (covar) info$TYPE1 else info$TYPE), row.names = info$ID)
  if (covar) cd$type2 <- factor(info$TYPE2)

  dds <- DESeqDataSetFromMatrix(raw[keep, ], cd, if (covar) ~ condition + type2 else ~ condition)
  dds <- DESeq(dds)
  res <- as.data.frame(results(dds, contrast = c("condition", trt, ctl)))
  res$FoldChange <- 2^res$log2FoldChange

  # 3b. 结果表 = 注释 + 统计量 + 本次两组样本的原始计数，按 padj 排序
  ids <- info$ID[cd$condition %in% c(trt, ctl)]
  tab <- merge(anno, data.frame(gene_id = rownames(res), res, raw[rownames(res), ids, drop = FALSE], check.names = FALSE), by = "gene_id", all.y = TRUE)
  tab <- tab[order(tab$padj, tab$pvalue), ]
  write.csv(tab, file.path(out, paste0(trt, "_vs_", ctl, ".csv")), row.names = FALSE)

  # 3c. GSEA pre-ranked 排序表：Wald 统计量（正负 = 方向，大小 = 证据强度）
  rnk <- na.omit(data.frame(id = tab[[if ("gene_name" %in% names(tab)) "gene_name" else "gene_id"]], stat = tab$stat))
  rnk <- rnk[!duplicated(rnk$id), ]
  rnk <- rnk[order(-rnk$stat), ]
  write.table(rnk, file.path(out, paste0(trt, "_vs_", ctl, ".rnk")), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)

  # 3d. 火山图。下溢为 0 的 p 值封顶在 300，否则标签挤成一条带
  v <- transform(tab, mlog10p = pmin(-log10(pmax(pvalue, 1e-300)), 300), sig = !is.na(padj) & padj < 0.05 & abs(log2FoldChange) > 1)
  pv <- ggplot(v, aes(log2FoldChange, mlog10p, colour = sig)) +
    geom_point(size = 0.6, alpha = 0.6) +
    scale_colour_manual(values = c(`FALSE` = "grey70", `TRUE` = "firebrick")) +
    labs(title = paste(trt, "vs", ctl), y = "-log10 p") +
    theme_bw()
  ggsave(file.path(out, paste0("volcano_", trt, "_vs_", ctl, ".pdf")), pv, width = 6, height = 5)

  # 3e. 热图：padj < 0.05 中上调前 50 + 下调前 50，VST 值按行 z-score
  s <- tab[!is.na(tab$padj) & tab$padj < 0.05, ]
  top <- c(head(s$gene_id[s$log2FoldChange > 0], 50), head(s$gene_id[s$log2FoldChange < 0], 50))
  if (length(top) >= 2) pheatmap(vsd[top, ids], scale = "row", show_rownames = length(top) <= 60,
    annotation_col = data.frame(group = cd[ids, "condition"], row.names = ids),
    filename = file.path(out, paste0("heatmap_top_", trt, "_vs_", ctl, ".pdf")))

  message(sprintf("%s vs %s: padj<0.05 = %d (up %d, down %d)", trt, ctl, nrow(s), sum(s$log2FoldChange > 0), sum(s$log2FoldChange < 0)))
}
