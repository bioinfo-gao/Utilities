#!/usr/bin/env Rscript
# =============================================================================
# 15_rasl_candidate_ranking.R  --  为 RASL-seq 面板挑脱靶候选基因
# =============================================================================
#
# 【目标】
#   RASL-seq（靶向剪接读出，可低成本测大量化合物/剂量）的面板放哪些基因：
#   按参照药引起的剪接变化大小排序，取前 N 个。
#
# 【在流程中的位置】
#   03 的 summarytable（必需） ──┐
#                                ├→ 【15 本脚本】 → 人工看 sashimi (06)、填毒理备注
#   11 的错配表（可选） ─────────┘
#
# 【输入】
#   --summarytable  03 的宽表（dPSI_<对比> 列）
#   --rank_regex    用哪些对比排序（参照药的对比名）
#   可选 --show_regex（表里展示哪些对比） --top 50  --motif x_5ss_mismatch.tsv
#
# 【输出】 --out 指定的 CSV：基因、各对比 |dPSI|、rank_score、rank，以及两个留空的人工列
#
# 【步骤】
#   步骤 0  加载包、读参数
#   步骤 1  取 dPSI 矩阵（NA 记 0）
#   步骤 2  打分排序
#   步骤 3  可选并入剪接位点错配
#   步骤 4  取前 N 写出
#
# 【排序规则】  rank_score = 参照药各剂量 |dPSI| 之和。
#   由幻灯片表格反推（表中行序与此完全一致），没有代码留存。
#
# 【用法】
#   Rscript 15_rasl_candidate_ranking.R --summarytable S.csv --rank_regex REF_ --out OUT.csv \
#           [--show_regex .] [--top 50] [--motif x_5ss_mismatch.tsv]
#
# 【来源】 Bioinformatics_consideration-1005-2022.pptx：第 9 页排序表，第 8 页供体序列，
#          第 10-13 页逐个候选的 sashimi 图
# =============================================================================


# 步骤 0 · 加载包、读命令行参数 ------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理
  library(data.table)   # fread / fwrite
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

opt <- parse_cli(list(summarytable = NA_character_, rank_regex = NA_character_, out = NA_character_,
                      show_regex = ".", top = 50, motif = ""))


# 步骤 1 · dPSI 矩阵 -----------------------------------------------------------

st <- fread(opt$summarytable, data.table = FALSE)
dcols <- grep("^dPSI_", names(st), value = TRUE)
show <- grep(opt$show_regex, dcols, value = TRUE)      # 展示列
rk <- grep(opt$rank_regex, dcols, value = TRUE)        # 排序列（参照药）
stopifnot(length(rk) > 0)

m <- abs(as.matrix(st[, union(show, rk), drop = FALSE]))
m[is.na(m)] <- 0                                       # 不是 DSG 记 0


# 步骤 2 · 打分排序 ------------------------------------------------------------

res <- data.frame(geneSymbol = st$geneSymbol, m, check.names = FALSE) %>%
  mutate(rank_score = rowSums(m[, rk, drop = FALSE]),      # 排序分
         n_comparisons_DSG = rowSums(m > 0)) %>%           # 在几个对比中受影响
  arrange(desc(rank_score)) %>%
  mutate(rank = row_number())


# 步骤 3 · 并入剪接位点错配（可选） --------------------------------------------
# 一个基因多个事件时取错配最少的

if (nzchar(opt$motif)) {
  mm <- fread(opt$motif) %>% group_by(gene) %>% summarise(min_mismatch = min(n_mismatch), any_nga_gt = max(nga_gt))
  res <- left_join(res, mm, by = c(geneSymbol = "gene"))
}


# 步骤 4 · 输出 ----------------------------------------------------------------

res$sashimi_checked <- ""      # 这两列留给人工填写（2022 年即如此）
res$tox_note <- ""
res <- head(res, opt$top)
fwrite(res, opt$out)
message(sprintf("ranked by sum of |dPSI| in: %s ; wrote top %d", paste(rk, collapse = ", "), nrow(res)))
