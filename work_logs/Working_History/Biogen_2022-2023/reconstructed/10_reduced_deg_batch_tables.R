#!/usr/bin/env Rscript
# =============================================================================
# 10_reduced_deg_batch_tables.R  --  下调基因 (reduced DEG) 的分批与合并汇总表
# =============================================================================
#
# 【目标】
#   化合物 vs DMSO 中哪些基因表达下降（关注点是脱靶导致的表达丢失，只看下调）。
#   按 2023-07 两位同事要求的两种版式各出一套，再出一张三批合并的全值表。
#
# 【在流程中的位置】
#   每个对比的 DESeq2 结果表 → 【10 本脚本】
#   与剪接结果的联合解释见 05_deg_x_dsg.R
#
# 【输入】 --design deg_design.tsv，列：batch  comparison  file
#   file 是一个对比的 DESeq2 tsv，需含 UniqueID, Gene.Name, log2FoldChange, padj
#   （当时只用 3x-IC50 剂量的对比）
#
# 【输出】 --out_dir
#   n_reduced_per_comparison.csv / .pdf   每个对比下调基因数
#   Magnus/batch<b>_reduced_expression.csv   各对比的基因清单左右并排（行与行不对应）
#   Jessica/batch<b>_reduced_expression.csv  按基因名对齐，一对比一列 log2FC
#   merged/all_batches_reduced_genes_full_values.csv
#       任一对比下调过的基因，列出它在所有对比里的 log2FC 和 padj（含不显著的值）
#
# 【步骤】
#   步骤 0  加载包、读参数和设计表
#   步骤 1  读所有 DESeq2 表，筛下调基因，计数
#   步骤 2  分批出 Magnus 版和 Jessica 版
#   步骤 3  出合并全值表
#   步骤 4  画计数柱图
#
# 【下调口径】  padj < 0.05 且 log2FC < -0.585（即下降到约 2/3，1.5 倍）
#   当时剔除了两个异常对比（下调基因上千），这里用 --exclude 指定。
#
# 【与原代码的差别】
#   阈值改为参数；padj 列按对比加后缀（原代码 merge 出现 padj.x / padj.y 重名）；新增计数表和柱图。
#
# 【用法】
#   Rscript 10_reduced_deg_batch_tables.R --design deg_design.tsv --out_dir deg_tables \
#           [--lfc -0.585 --padj 0.05 --exclude cmpX_3x,cmpY_3x]
#
# 【来源】 01_Projects/TST12086/code/12086.R 第 1174-1757 行（"run.04.DEG_counts_plot_ranking_batch123..."）
# =============================================================================


# 步骤 0 · 加载包、读参数和设计表 ----------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理与作图
  library(data.table)   # fread 与 data.table 语法
})

# 解析 --key value / --key=value。默认值为 NA 的参数必填
parse_cli <- function(defaults) {
  a <- commandArgs(TRUE)
  o <- defaults
  i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i])
    v <- NA
    if (grepl("=", k)) {
      v <- sub("^[^=]*=", "", k)
      k <- sub("=.*$", "", k)
    } else {
      v <- a[i + 1]
      i <- i + 1
    }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v
    i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}

opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, lfc = -0.585, padj = 0.05, exclude = ""))
for (d in c("Magnus", "Jessica", "merged")) dir.create(file.path(opt$out_dir, d), recursive = TRUE, showWarnings = FALSE)

des <- fread(opt$design) %>% mutate(batch = as.character(batch))
excl <- strsplit(opt$exclude, ",")[[1]]
if (length(excl)) {
  message("excluded: ", paste(intersect(excl, des$comparison), collapse = ", "))   # 打印实际剔掉了哪些
  des <- filter(des, !comparison %in% excl)
}
stopifnot(!anyDuplicated(des$comparison))


# 步骤 1 · 读表、筛下调基因 ----------------------------------------------------

tabs <- setNames(lapply(des$file, function(f) fread(f, select = c("UniqueID", "Gene.Name", "log2FoldChange", "padj"))), des$comparison)
red <- lapply(tabs, function(t) t[which(t$log2FoldChange < opt$lfc & t$padj < opt$padj), ])   # which() 顺带丢掉 NA

cnt <- tibble(batch = des$batch, comparison = des$comparison, n_tested = map_int(tabs, nrow), n_reduced = map_int(red, nrow))
fwrite(cnt, file.path(opt$out_dir, "n_reduced_per_comparison.csv"))
print(cnt)


# 步骤 2 · 分批的两种版式 ------------------------------------------------------

# 行数不同的表左右拼接，短的用 NA 补齐（替代 rowr::cbind.fill）
cbind_fill <- function(lst) {
  n <- max(c(0, map_int(lst, nrow)))
  bind_cols(lapply(lst, function(x) {
    x <- as.data.frame(x)
    x[seq_len(n), , drop = FALSE]
  }), .name_repair = "minimal")
}

for (b in unique(des$batch)) {
  cm <- des$comparison[des$batch == b]

  # Magnus 版：每个对比三列（ID、基因名、log2FC），清单并排
  mag <- cbind_fill(lapply(seq_along(cm), function(i) {
    x <- red[[cm[i]]][, c("UniqueID", "Gene.Name", "log2FoldChange")]
    setNames(x, c("UniqueID", "Gene.Name", sprintf("Index%d_%s_Batch%s_log2FoldChange", i, cm[i], b)))
  }))
  write.csv(mag, file.path(opt$out_dir, "Magnus", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE, na = "")

  # Jessica 版：按基因名 full join；同名基因有多行时取 log2FC 最小的一行
  jes <- reduce(lapply(cm, function(c) red[[c]][, .(Gene.Name, log2FoldChange)] %>%
                         group_by(Gene.Name) %>% slice_min(log2FoldChange, n = 1, with_ties = FALSE) %>% ungroup() %>%
                         rename(!!paste0(c, "_log2FoldChange") := log2FoldChange)),
                full_join, by = "Gene.Name")
  write.csv(jes, file.path(opt$out_dir, "Jessica", sprintf("batch%s_reduced_expression.csv", b)), row.names = FALSE)
}


# 步骤 3 · 合并全值表 ----------------------------------------------------------

# 任一对比中下调过的基因 ID
detected <- unique(unlist(lapply(red, `[[`, "UniqueID")))

# 从完整结果（不是筛后的）取这些基因的值，逐对比按 UniqueID 拼接，基因名取非缺失的那个
full <- reduce(lapply(des$comparison, function(c) tabs[[c]][UniqueID %in% detected, .(UniqueID, Gene.Name, log2FoldChange, padj)] %>%
                        rename(!!paste0(c, "_log2FoldChange") := log2FoldChange, !!paste0(c, "_padj") := padj)),
               function(x, y) full_join(x, y, by = "UniqueID") %>%
                 mutate(Gene.Name = coalesce(Gene.Name.x, Gene.Name.y)) %>% select(-Gene.Name.x, -Gene.Name.y))
full <- as.data.frame(relocate(full, UniqueID, Gene.Name))

# 新增一列：该基因在几个对比中达到下调标准，并按它从多到少排序
hit <- vapply(des$comparison, function(c)
  coalesce(full[[paste0(c, "_log2FoldChange")]] < opt$lfc & full[[paste0(c, "_padj")]] < opt$padj, FALSE), logical(nrow(full)))
full$n_comparisons_reduced <- rowSums(matrix(hit, nrow = nrow(full)))
full <- full[order(-full$n_comparisons_reduced), ]

write.csv(full, file.path(opt$out_dir, "merged", "all_batches_reduced_genes_full_values.csv"), row.names = FALSE)
message(sprintf("genes reduced in >= 1 comparison: %d", length(detected)))


# 步骤 4 · 计数柱图 ------------------------------------------------------------

g <- ggplot(cnt, aes(fct_reorder(comparison, n_reduced), n_reduced, fill = batch)) +
  geom_col() +
  coord_flip() +
  labs(x = NULL, y = sprintf("Reduced genes (padj < %s, log2FC < %s)", opt$padj, opt$lfc)) +
  theme_bw()
ggsave(file.path(opt$out_dir, "n_reduced_per_comparison.pdf"), g, width = 8, height = 0.25 * nrow(cnt) + 2)
