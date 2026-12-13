#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 03  --  胰腺癌 (PDAC) 间质亚型打分与样本聚类
# =============================================================================
#
# 【目标】
#   Merchant 实验室（A. Dosch, 2020-07 至 09）：每个样本里"激活间质"与"正常间质"
#   特征各占多少，并按特征基因把样本分群。
#
# 【在流程中的位置】
#   基因计数矩阵 + 特征权重表（来自客户的参考文献） → 【03 本脚本】
#
# 【输入】 位置参数
#   $1  counts.csv       行 = gene symbol，列 = 样本
#   $2  gene_length.csv  gene, length_bp
#   $3  signature.csv    gene, factor, weight（需自备，原文件未保存）
#   $4  输出目录
#   可选 $5 激活因子名  $6 正常因子名  $7 top(50)  $8 k(3)
#
# 【输出】
#   FPKM.csv
#   signature_genes_not_matched.csv            没对上的特征基因（多为别名问题）
#   signature_component_fraction_per_sample.csv
#   sample_cluster_k<k>.csv
#   heatmap_top<top>_stroma_genes_log2FPKM.pdf
#
# 【步骤】（邮件里 ZG 写的 5 步）
#   步骤 1  去掉无基因名的行
#   步骤 2  counts → FPKM（每百万读段每千碱基的片段数）
#   步骤 3  取特征基因
#   步骤 4  FPKM x 权重矩阵 = 每个样本的因子得分
#   步骤 5  按样本归一化成占比
#   步骤 6  两类间质各取权重前 50 基因 → log2 FPKM 热图 + Ward 聚类（James Ban 的要求）
#
# 【注意】  别名会导致匹配丢失（如 LHFPL6 与 LHFP），请查看未匹配清单。
#   log2 的伪计数 1 是我定的（原记录没有）。
#
# 【用法】
#   Rscript 03_stroma_signature_score_heatmap.R counts.csv gene_length.csv signature.csv out
#
# 【来源】 邮件往来 2020-07-29 至 31、2020-09-05
#   (original_recovered/10_*/d_*/2020-07_Austin_stroma_top50_genes_heatmap_cutree.txt)
# =============================================================================


suppressPackageStartupMessages(library(pheatmap))


# 步骤 0 · 参数 ----------------------------------------------------------------

a <- commandArgs(TRUE)
cnt <- read.csv(a[1], row.names = NULL, check.names = FALSE, stringsAsFactors = FALSE)
len <- read.csv(a[2], stringsAsFactors = FALSE)
sig <- read.csv(a[3], stringsAsFactors = FALSE)
out <- a[4]
act <- if (length(a) >= 5) a[5] else "Activated stroma"
nor <- if (length(a) >= 6) a[6] else "Normal stroma"
top <- if (length(a) >= 7) as.integer(a[7]) else 50
k <- if (length(a) >= 8) as.integer(a[8]) else 3
dir.create(out, showWarnings = FALSE, recursive = TRUE)


# 步骤 1 · 清理基因名 ----------------------------------------------------------

g <- cnt[[1]]
cnt <- as.matrix(cnt[, -1])
keep <- !is.na(g) & trimws(g) != ""
cnt <- rowsum(cnt[keep, , drop = FALSE], g[keep])          # 同名基因的计数相加


# 步骤 2 · FPKM ----------------------------------------------------------------

L <- len$length_bp[match(rownames(cnt), len$gene)]
cnt <- cnt[!is.na(L), , drop = FALSE]                      # 查不到长度的基因丢掉
L <- L[!is.na(L)]
fpkm <- t(t(cnt / (L / 1e3)) / (colSums(cnt) / 1e6))       # 先除基因长度(kb)，再除样本总量(百万)
write.csv(fpkm, file.path(out, "FPKM.csv"))


# 步骤 3 · 特征权重矩阵 --------------------------------------------------------

W <- xtabs(weight ~ gene + factor, data = sig)             # 长表 → 基因 x 因子
W <- unclass(W)
miss <- setdiff(rownames(W), rownames(fpkm))
write.csv(data.frame(signature_gene_not_in_data = miss), file.path(out, "signature_genes_not_matched.csv"), row.names = FALSE)
message(sprintf("signature genes: %d, matched: %d, unmatched (check aliases): %d", nrow(W), nrow(W) - length(miss), length(miss)))
cg <- intersect(rownames(W), rownames(fpkm))


# 步骤 4-5 · 打分并转为占比 ----------------------------------------------------

S <- t(fpkm[cg, , drop = FALSE]) %*% W[cg, , drop = FALSE]     # 样本 x 因子
P <- S / rowSums(S)                                            # 每个样本各因子占比之和 = 1
write.csv(round(P, 4), file.path(out, "signature_component_fraction_per_sample.csv"))


# 步骤 6 · 热图与聚类 ----------------------------------------------------------

# 某因子里权重最高的前 top 个基因
pick <- function(f) {
  w <- sig[sig$factor == f & sig$gene %in% rownames(fpkm), ]
  head(w$gene[order(-w$weight)], top)
}
ga <- pick(act)
gn <- pick(nor)
gs <- unique(c(ga, gn))
message(sprintf("top genes: %d activated + %d normal = %d unique", length(ga), length(gn), length(gs)))

lg <- log2(fpkm[gs, , drop = FALSE] + 1)
hc <- hclust(dist(t(lg), method = "euclidean"), method = "ward.D2")    # 样本聚类
cls <- cutree(hc, k = k)
write.csv(data.frame(sample = names(cls), cluster = cls), file.path(out, paste0("sample_cluster_k", k, ".csv")), row.names = FALSE)

# 行注释：基因属于哪套特征；列注释：样本属于哪个群
ann_r <- data.frame(row.names = gs, signature = ifelse(gs %in% ga & gs %in% gn, "both", ifelse(gs %in% ga, act, nor)))
ann_c <- data.frame(row.names = names(cls), cluster = factor(cls))
pheatmap(lg, scale = "row", cluster_cols = hc, annotation_row = ann_r, annotation_col = ann_c, cutree_cols = k,
         fontsize_col = 4, fontsize_row = 4, width = max(10, ncol(lg) / 6), height = 12,
         filename = file.path(out, paste0("heatmap_top", top, "_stroma_genes_log2FPKM.pdf")))
print(table(cluster = cls))
