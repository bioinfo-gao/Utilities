#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 04  --  给组织类型未知的样本归类，并找重复文库
# =============================================================================
#
# 【目标】
#   Abreu/Burgueno IBD 队列 #2（2020-03）：5 个样本组织类型为 "NA"，用 PCA 和
#   层次聚类判断归属；同时发现重复建库（如 73_S45 与 73-r_S62）。
#
# 【在流程中的位置】
#   02 输出的 norm.data.vst.csv → 【04 本脚本】 → 人工确认后改样本表，重跑 02
#
# 【输入】
#   $1  vst.csv          基因 x 样本，首列 gene_id
#   $2  sample_info.csv  列 ID, TISSUE（NA = 未知）
#   $3  输出目录
#
# 【输出】
#   assigned_unknown_tissue.csv       未知样本的推断组织
#   hclust_samples.pdf                样本聚类树
#   possible_duplicate_libraries.csv  疑似重复的样本对
#
# 【步骤】
#   步骤 1  读数据
#   步骤 2  最近质心法归类（高变基因的前 5 个主成分）
#   步骤 3  聚类树
#   步骤 4  按相关系数找重复
#
# 【判据】  Pearson r > 0.995 记为疑似重复。只提示，不自动删除。
#
# 【用法】  Rscript 04_assign_unknown_samples_and_duplicates.R vst.csv sample_info.csv out
#
# 【来源】 邮件 17e2e1331d5a305b（代码没有保存，按描述重建）
# =============================================================================


suppressPackageStartupMessages({
  library(ggplot2)
})


# 步骤 1 · 读数据 --------------------------------------------------------------

a <- commandArgs(TRUE)
dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
v <- read.csv(a[1], row.names = 1, check.names = FALSE)
v <- as.matrix(v[, sapply(v, is.numeric)])                  # 丢掉注释文字列
info <- read.csv(a[2], stringsAsFactors = FALSE)
info <- info[match(colnames(v), info$ID), ]                 # 按矩阵列顺序对齐


# 步骤 2 · 最近质心归类 --------------------------------------------------------

top <- order(apply(v, 1, var), decreasing = TRUE)[1:min(2000, nrow(v))]     # 方差最大的 2000 个基因
pc <- prcomp(t(v[top, ]))$x[, 1:5]
known <- !is.na(info$TISSUE) & info$TISSUE != "NA"
cent <- apply(pc[known, ], 2, function(x) tapply(x, info$TISSUE[known], mean))   # 每种已知组织的中心点

# 每个未知样本归到欧氏距离最近的中心
assign <- sapply(which(!known), function(i) {
  d <- apply(cent, 1, function(c) sqrt(sum((pc[i, ] - c)^2)))
  names(which.min(d))
})
out <- data.frame(ID = info$ID[!known], assigned_tissue = assign)
write.csv(out, file.path(a[3], "assigned_unknown_tissue.csv"), row.names = FALSE)
print(out)


# 步骤 3 · 聚类树（用来目视核对归类结果） --------------------------------------

hc <- hclust(as.dist(1 - cor(v[top, ])), "average")         # 距离 = 1 - 相关系数
pdf(file.path(a[3], "hclust_samples.pdf"), width = 14, height = 6)
plot(hc, labels = paste0(info$ID, " [", info$TISSUE, "]"), cex = 0.6)
dev.off()


# 步骤 4 · 疑似重复文库 --------------------------------------------------------

r <- cor(v[top, ])
r[lower.tri(r, diag = TRUE)] <- NA                          # 每对只看一次
dup <- which(r > 0.995, arr.ind = TRUE)
write.csv(data.frame(s1 = colnames(v)[dup[, 1]], s2 = colnames(v)[dup[, 2]], r = r[dup]), file.path(a[3], "possible_duplicate_libraries.csv"), row.names = FALSE)
