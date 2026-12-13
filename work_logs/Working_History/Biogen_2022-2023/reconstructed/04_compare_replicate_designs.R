#!/usr/bin/env Rscript
# =============================================================================
# 04_compare_replicate_designs.R  --  去掉一个重复（4 vs 4 → 3 vs 3）DSG 变不变
# =============================================================================
#
# 【目标】
#   回答实验设计问题：每组 3 个重复是否足够，还是必须 4 个。
#
# 【在流程中的位置】
#   01（加 EXCLUDE_PATTERN=rep4 再跑一遍）→ 02 → 03
#   两套设计各得到一个 binary_*.csv  →  【04 本脚本】
#
# 【输入】 位置参数
#   $1  4 vs 4 的 binary_*.csv（03 的输出）
#   $2  3 vs 3 的 binary_*.csv（同一细胞系、同样的对比）
#   $3  输出目录
#
# 【输出】
#   4vs4_vs_3vs3_overlap.csv   每个对比：共有 / 仅 4vs4 / 仅 3vs3 / Jaccard
#   UpSet_4vs4_3vs3.pdf        所有列的重叠图
#
# 【步骤】
#   步骤 1  读两个矩阵，列名加设计前缀后按基因合并
#   步骤 2  逐个对比统计重叠
#   步骤 3  写表、画 UpSet
#
# 【来源】 4vs3_3vs3.R（2023-09-25）
# =============================================================================


suppressPackageStartupMessages({
  library(tidyverse)   # 表格整理
  library(UpSetR)      # 多集合重叠图
})


# 步骤 1 · 读入并合并 ----------------------------------------------------------

a <- commandArgs(TRUE)
f4 <- a[1]
f3 <- a[2]
out <- a[3]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# 读一个 0/1 矩阵（行 = 基因），列名加上 "4vs4_" / "3vs3_" 前缀
rd <- function(f, tag)
  read.csv(f, check.names = FALSE) %>% column_to_rownames("gene") %>% rename_with(~ paste0(tag, "_", .x))

m <- merge(rd(f4, "4vs4"), rd(f3, "3vs3"), by = 0, all = TRUE) %>% column_to_rownames("Row.names")
m[is.na(m)] <- 0       # 某套设计里完全没出现的基因 = 不是 DSG


# 步骤 2 · 逐对比统计 ----------------------------------------------------------
# 只比较两套设计都有的对比

cmp <- intersect(sub("^4vs4_", "", grep("^4vs4_", names(m), value = TRUE)),
                 sub("^3vs3_", "", grep("^3vs3_", names(m), value = TRUE)))

res <- map_dfr(cmp, function(cc) {
  x <- m[[paste0("4vs4_", cc)]]
  y <- m[[paste0("3vs3_", cc)]]
  tibble(comparison = cc,
         both      = sum(x & y),
         only_4vs4 = sum(x & !y),                       # 减少重复后丢掉的基因
         only_3vs3 = sum(!x & y),                       # 减少重复后新冒出来的基因
         jaccard   = sum(x & y) / max(1, sum(x | y)))   # 交集 / 并集
})


# 步骤 3 · 输出 ----------------------------------------------------------------

write.csv(res, file.path(out, "4vs4_vs_3vs3_overlap.csv"), row.names = FALSE)
print(res)

pdf(file.path(out, "UpSet_4vs4_3vs3.pdf"), width = 12, height = 7, onefile = FALSE)
print(upset(m, nsets = ncol(m), order.by = "freq"))
dev.off()
