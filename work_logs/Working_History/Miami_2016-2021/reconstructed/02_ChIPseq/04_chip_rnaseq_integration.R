#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 04  --  RNA-seq x H3K27ac x H3K27me3 三向交叉分类
# =============================================================================
#
# 【目标】
#   Briegel 实验室（MCF7 中的 LBH，2020-10）：表达上调的基因是否伴随激活标记
#   增加 / 抑制标记减少，下调基因反之。
#
# 【在流程中的位置】
#   RNA 差异表 + 两张 ChIP 差异表（PI 提供，每行一个区域，无重复） → 【04 本脚本】
#   → IPA（网页）
#
# 【生物学预期配对】
#   RNA 上调  ↔  H3K27ac 上升  和/或  H3K27me3 下降
#   RNA 下调  ↔  H3K27ac 下降  和/或  H3K27me3 上升
#
# 【输入】 位置参数
#   $1  rna_DE.csv   gene_name, log2FoldChange, padj
#   $2  ac.csv       gene, log2ratio[, region]
#   $3  me3.csv      gene, log2ratio[, region]
#   $4  输出目录
#   可选 $5 prefix(MCF7)  $6 rna_padj(0.05)  $7 chip_min_abs_log2(0)
#
# 【输出】
#   <prefix>_DE_{up,down}_Ac_{up,down}[_me3_{down,up}].csv   6 个组合
#   venn_overlap_counts.csv                                  Venn 图背后的计数
#   IPA_input_RNA_and_(Ac_or_me3).csv
#
# 【步骤】
#   步骤 1  读表、定义 RNA 上/下调基因
#   步骤 2  把 ChIP 区域汇总到基因方向
#   步骤 3  6 个组合的交集表
#   步骤 4  Venn 计数
#   步骤 5  IPA 输入（三向交集太小，改用 RNA ∩ (Ac ∪ me3)，2020-10-21）
#
# 【自定规则】（当时未记录）  RNA DE = padj < 0.05；一个 ChIP 基因所有区域 log2 ratio
#   都 > 0 记 up，都 < 0 记 down，方向不一记 mixed。
#
# 【用法】
#   Rscript 04_chip_rnaseq_integration.R rna_DE.csv h3k27ac.csv h3k27me3.csv integ MCF7
#
# 【来源】 邮件往来 2020-09-25 至 10-21
#   (original_recovered/10_*/d_*/2020-10_Briegel_ChIPseq_x_RNAseq_integration.txt)
# =============================================================================


# 步骤 1 · 读表与 RNA 分组 -----------------------------------------------------

a <- commandArgs(TRUE)
rna <- read.csv(a[1], stringsAsFactors = FALSE)
ac <- read.csv(a[2], stringsAsFactors = FALSE)
me <- read.csv(a[3], stringsAsFactors = FALSE)
out <- a[4]
pre <- if (length(a) >= 5) a[5] else "MCF7"
rp <- if (length(a) >= 6) as.numeric(a[6]) else 0.05      # RNA padj 阈值
cmin <- if (length(a) >= 7) as.numeric(a[7]) else 0       # ChIP |log2 ratio| 下限
dir.create(out, showWarnings = FALSE, recursive = TRUE)

rna <- rna[!is.na(rna$padj) & rna$padj < rp & !is.na(rna$log2FoldChange), ]
de_up <- unique(rna$gene_name[rna$log2FoldChange > 0])
de_dn <- unique(rna$gene_name[rna$log2FoldChange < 0])


# 步骤 2 · ChIP 区域 → 基因方向 ------------------------------------------------
# 返回命名向量：基因 → "up" / "down" / "mixed"

chip_dir <- function(t, nm) {
  t <- t[!is.na(t$log2ratio) & abs(t$log2ratio) > cmin & t$gene != "", ]
  s <- tapply(t$log2ratio, t$gene, function(v) if (all(v > 0)) "up" else if (all(v < 0)) "down" else "mixed")
  message(nm, ": ", paste(names(table(s)), table(s), sep = "=", collapse = " "))
  s
}
acd <- chip_dir(ac, "H3K27ac genes")
med <- chip_dir(me, "H3K27me3 genes")

sets <- list(DE_up = de_up, DE_down = de_dn,
             Ac_up = names(acd)[acd == "up"], Ac_down = names(acd)[acd == "down"],
             me3_up = names(med)[med == "up"], me3_down = names(med)[med == "down"])


# 步骤 3 · 6 个组合 ------------------------------------------------------------
# 前 3 个是下调方向，后 3 个是上调方向

combos <- list(c("DE_down", "Ac_down"), c("DE_down", "me3_up"), c("DE_down", "Ac_down", "me3_up"),
               c("DE_up", "Ac_up"), c("DE_up", "me3_down"), c("DE_up", "Ac_up", "me3_down"))
pick <- function(t, g) t[t$gene %in% g, , drop = FALSE]

counts <- list()
for (cb in combos) {
  g <- Reduce(intersect, sets[cb])
  tab <- rna[rna$gene_name %in% g, ]
  # 表的列顺序：RNA 列，然后 Ac 列（.x），然后 me3 列（.y）
  if ("Ac_up" %in% cb || "Ac_down" %in% cb) tab <- merge(tab, pick(ac, g), by.x = "gene_name", by.y = "gene", suffixes = c("", ".x"))
  if ("me3_up" %in% cb || "me3_down" %in% cb) tab <- merge(tab, pick(me, g), by.x = "gene_name", by.y = "gene", suffixes = c(".x", ".y"))
  f <- paste0(pre, "_", paste(sub("^(DE|Ac|me3)_", "\\1_", cb), collapse = "_"), ".csv")
  write.csv(tab, file.path(out, f), row.names = FALSE)
  counts[[f]] <- data.frame(file = f, genes = length(g), rows = nrow(tab))   # rows > genes 说明一基因多区域
}


# 步骤 4 · Venn 计数 -----------------------------------------------------------
# 所有 RNA x Ac x me3 方向组合（含"不符合预期"的方向，便于对照）

v <- list()
for (d in c("DE_up", "DE_down")) for (x in c("Ac_up", "Ac_down")) for (y in c("me3_up", "me3_down"))
  v[[length(v) + 1]] <- data.frame(RNA = d, Ac = x, me3 = y, n_RNA = length(sets[[d]]), n_Ac = length(sets[[x]]), n_me3 = length(sets[[y]]),
                                   RNA_Ac = length(intersect(sets[[d]], sets[[x]])), RNA_me3 = length(intersect(sets[[d]], sets[[y]])),
                                   all3 = length(Reduce(intersect, sets[c(d, x, y)])))
write.csv(do.call(rbind, v), file.path(out, "venn_overlap_counts.csv"), row.names = FALSE)


# 步骤 5 · IPA 输入 ------------------------------------------------------------

ipa <- unique(c(intersect(c(de_up, de_dn), names(acd)), intersect(c(de_up, de_dn), names(med))))
write.csv(rna[rna$gene_name %in% ipa, ], file.path(out, "IPA_input_RNA_and_(Ac_or_me3).csv"), row.names = FALSE)

print(do.call(rbind, counts))
message("IPA input genes (RNA ∩ (Ac ∪ me3)): ", length(ipa))
