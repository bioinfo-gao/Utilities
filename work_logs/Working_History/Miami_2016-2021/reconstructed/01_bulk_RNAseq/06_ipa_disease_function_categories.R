#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 06  --  把 IPA 的"疾病与功能"结果按顶层类别汇总
# =============================================================================
#
# 【目标】
#   IPA 的 "Diseases and Bio Functions" 导出有成百上千行，按顶层类别计数，
#   每类给一个保守的显著性指标（Oandy/Toborek 报告, 2021-10-25）。
#   IPA = Ingenuity Pathway Analysis（网页分析软件）。
#
# 【在流程中的位置】
#   02 的 DE 表 → IPA 网页（人工） → 导出 txt → 【06 本脚本】
#
# 【输入】
#   $1  IPA 导出的 txt（制表符分隔）
#   $2  输出前缀
#   $3  校正 p 阈值，默认 0.25
#
# 【输出】  <prefix>_top_level_category_summary.csv / .pdf
#
# 【步骤】
#   步骤 1  找到真正的表头行并读表
#   步骤 2  过滤，把多类别的条目拆开
#   步骤 3  按类别汇总、作图
#
# 【口径】
#   n_functions  该类别下的功能条目数
#   Max_adjp     该类别里最大的校正 p（保守代表值）
#   自定规则（当时未记录）：一个条目列在多个类别时，每类各计一次
#
# 【用法】
#   Rscript 06_ipa_disease_function_categories.R ipa_diseases_bio_functions.txt ipa/X_vs_Y 0.25
#
# 【来源】 Oandy_result-and-method-2021-10-25.docx。同一报告：IPA 用 FDR<0.25
#          （两个比较另加 |log2FC|>0.585）；Canonical Pathways 中 adj p<0.25 且 p<0.05
#          送 Cytoscape EnrichmentMap（交互操作，未脚本化）。
# =============================================================================


suppressPackageStartupMessages({
  library(data.table)   # 读表与分组汇总
  library(ggplot2)
})


# 步骤 1 · 读 IPA 导出 ---------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[2]
cut <- if (length(a) >= 3) as.numeric(a[3]) else 0.25

L <- readLines(a[1])
h <- grep("^Categories\t", L)[1]                        # IPA 在表头前面还放了标题/版权行
stopifnot(!is.na(h))
d <- fread(text = L[h:length(L)], sep = "\t", check.names = FALSE)

pc <- grep("B-H|adj", names(d), value = TRUE, ignore.case = TRUE)[1]     # 校正 p 值列（列名随版本变）
if (is.na(pc)) stop("no B-H corrected p-value column in the export (ask IPA to compute it)")
ann <- grep("Annotation", names(d), value = TRUE)[1]                     # 功能注释列


# 步骤 2 · 过滤并拆分类别 ------------------------------------------------------

d <- d[get(pc) < cut]
# "Categories" 是逗号分隔的多值，拆成一类一行
long <- d[, .(category = trimws(unlist(strsplit(Categories, ",")))), by = c(ann, pc)]


# 步骤 3 · 汇总与作图 ----------------------------------------------------------

s <- long[, .(n_functions = uniqueN(get(ann)), Max_adjp = max(get(pc))), by = category][order(-n_functions)]
fwrite(s, paste0(out, "_top_level_category_summary.csv"))
print(s)

g <- ggplot(s, aes(reorder(category, n_functions), n_functions, fill = -log10(Max_adjp))) +
  geom_col() +
  coord_flip() +
  theme_bw() +
  labs(x = NULL, y = sprintf("Functions with %s < %s", pc, cut), fill = "-log10(Max_adjp)")
ggsave(paste0(out, "_top_level_category_summary.pdf"), g, width = 8, height = 0.25 * nrow(s) + 2)
