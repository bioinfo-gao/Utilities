#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 04  --  可及性变化与表达变化是否一致
# =============================================================================
#
# 【目标】
#   Moro/Malek IL-2 Treg 项目（2020-2021）：
#   (1) 基因按"更开放/更不开放" x "上调/下调"分四类（都相对 PBS 对照）
#   (2) 两种处理的 log2FC 有多相似（Spearman）
#
# 【在流程中的位置】
#   02 的 DA 结果（按基因整理） + RNA-seq DE 结果 → 【04 本脚本】
#
# 【输入】
#   $1  atac_DA.csv   gene, log2FoldChange, pvalue
#   $2  rna_DE.csv    gene_name, log2FoldChange, padj
#   $3  输出目录
#   $4  可选 第二个处理的 rna_DE.csv（做 Spearman）
#
# 【输出】
#   ATAC_x_RNA_four_categories.csv, ATAC_x_RNA_2x2_counts.csv,
#   integration_summary.csv, log2FC_treatment1_vs_treatment2.pdf（给了 $4 时）
#
# 【步骤】
#   步骤 1  读表
#   步骤 2  筛显著 ATAC 峰（一基因一行）与显著 DE 基因
#   步骤 3  合并分四类、Fisher 检验
#   步骤 4  可选：两处理间 Spearman
#
# 【阈值】（论文方法原文，A. Moro 2021-04-22 再确认）
#   ATAC  倍数 >= 1.5 且 P < 0.05
#   RNA   倍数 >= 2   且 FDR <= 0.01
#   审稿用语："more accessible / less accessible"，不用 "opening / closing"
#
# 【自定部分】  一个基因有多个显著峰时取 p 最小峰的方向，方向不一致的基因单独计数；
#   2x2 表的 Fisher 检验是我加的（原方法没有）。
#
# 【用法】
#   Rscript 04_atac_rnaseq_integration.R atac_DA.csv rna_DE.csv out [rna_DE_2nd.csv]
# =============================================================================


# 步骤 1 · 读表 ----------------------------------------------------------------

a <- commandArgs(TRUE)
at <- read.csv(a[1], stringsAsFactors = FALSE)
rn <- read.csv(a[2], stringsAsFactors = FALSE)
out <- a[3]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# 相关系数 → 文字强度（论文的分档：.00-.19 very weak ... .80-1.0 very strong）
lab <- function(x) ifelse(abs(x) < .2, "very weak", ifelse(abs(x) < .4, "weak", ifelse(abs(x) < .6, "moderate", ifelse(abs(x) < .8, "strong", "very strong"))))


# 步骤 2 · 筛选 ----------------------------------------------------------------

# ATAC：显著峰；记下方向矛盾的基因；每个基因留 p 最小的峰
sa <- at[!is.na(at$pvalue) & at$pvalue < 0.05 & abs(at$log2FoldChange) >= log2(1.5) & !is.na(at$gene) & at$gene != "", ]
mixed <- names(which(tapply(sign(sa$log2FoldChange), sa$gene, function(s) length(unique(s)) > 1)))
sa <- sa[order(sa$pvalue), ]
sa <- sa[!duplicated(sa$gene), ]
sa$ATAC <- ifelse(sa$log2FoldChange > 0, "more_accessible", "less_accessible")

# RNA
sr <- rn[!is.na(rn$padj) & rn$padj <= 0.01 & abs(rn$log2FoldChange) >= 1, ]
sr$RNA <- ifelse(sr$log2FoldChange > 0, "up", "down")


# 步骤 3 · 四分类 --------------------------------------------------------------

m <- merge(sa[, c("gene", "log2FoldChange", "pvalue", "ATAC")], sr[, c("gene_name", "log2FoldChange", "padj", "RNA")],
           by.x = "gene", by.y = "gene_name", suffixes = c(".ATAC", ".RNA"))
m$mixed_ATAC_direction <- m$gene %in% mixed
m$category <- paste(m$ATAC, m$RNA, sep = "__")

tab <- table(factor(m$ATAC, c("more_accessible", "less_accessible")), factor(m$RNA, c("up", "down")))
print(tab)
ft <- fisher.test(tab)        # 两个方向是否相关（优势比 > 1 = 同向多）
message(sprintf("concordance odds ratio %.2f, Fisher p = %.3g", ft$estimate, ft$p.value))

write.csv(m[order(m$category, m$padj), ], file.path(out, "ATAC_x_RNA_four_categories.csv"), row.names = FALSE)
write.csv(as.data.frame.matrix(tab), file.path(out, "ATAC_x_RNA_2x2_counts.csv"))
write.csv(data.frame(n_sig_ATAC_genes = nrow(sa), n_sig_RNA_genes = nrow(sr), n_both = nrow(m), n_mixed_ATAC_direction = length(mixed),
                     fisher_OR = unname(ft$estimate), fisher_p = ft$p.value), file.path(out, "integration_summary.csv"), row.names = FALSE)


# 步骤 4 · 两种处理的表达变化相关性（可选） ------------------------------------
# 用全部共有基因（不只显著的）

if (length(a) >= 4) {
  r2 <- read.csv(a[4], stringsAsFactors = FALSE)
  j <- merge(rn[, c("gene_name", "log2FoldChange")], r2[, c("gene_name", "log2FoldChange")], by = "gene_name", suffixes = c(".t1", ".t2"))
  j <- j[complete.cases(j), ]
  ct <- suppressWarnings(cor.test(j$log2FoldChange.t1, j$log2FoldChange.t2, method = "spearman"))
  message(sprintf("Spearman rho = %.3f (%s), n = %d genes, p = %.3g", ct$estimate, lab(ct$estimate), nrow(j), ct$p.value))
  pdf(file.path(out, "log2FC_treatment1_vs_treatment2.pdf"))
  smoothScatter(j$log2FoldChange.t1, j$log2FoldChange.t2,
      xlab = "log2FC treatment 1 vs control", ylab = "log2FC treatment 2 vs control", main = sprintf("Spearman rho = %.2f", ct$estimate))
  abline(0, 1, lty = 2)       # y = x 参考线
  dev.off()
}
