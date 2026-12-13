#!/usr/bin/env Rscript
# =============================================================================
# 09_cross_batch_dsg_consistency.R  --  跨批次、跨剂量的 DSG 是否一致
# =============================================================================
#
# 【目标】
#   同一化合物在多个 RNA-seq 批次里跑过：脱靶基因能不能重复出现？
#   低剂量倍数下的 DSG 在高剂量下是否也在？
#
# 【在流程中的位置】
#   每个批次各自跑 01 → 02 → 03，得到各自的 summarytable
#                                        ↓
#                               【09 本脚本】
#
# 【输入】 --design design.tsv，每行一个对比，列：
#   batch         批次（当时 1 = TST11872，2 = TST11955，3 = TST12086）
#   summarytable  该批次 03 输出的 summarytable_*.csv 路径
#   comparison    该表里 "dPSI_" 之后的后缀
#   cell, compound, dose
#
# 【输出】 --out_dir，三部分对应三个问题
#   A_per_batch/                     每个 批次x细胞x剂量：基因 x 化合物 的 |dPSI| 表和热图
#   B_per_compound_across_batches/   每个化合物：各批次并排的热图
#   B_batch_pair_DSG_overlap.csv     批次两两之间 DSG 的交集与 Jaccard
#   C_3x_supported_by_10x.csv        低倍数 DSG 有多少在高倍数也出现
#
# 【步骤】
#   步骤 0  加载包、读参数和设计表
#   步骤 1  所有 summarytable 读成一张长表
#   步骤 A  按批次
#   步骤 B  按化合物跨批次
#   步骤 C  低剂量是否被高剂量支持
#
# 【需要注意】
#   C 部分的定义是推断的：原代码里生成 "3x_supported_by_10x" 列的部分没有找回。
#   这里定义为"低倍数的 DSG，且在同化合物/细胞/批次的高倍数也是 DSG"。复用前请确认。
#
# 【用法】
#   Rscript 09_cross_batch_dsg_consistency.R --design design.tsv --out_dir xbatch [--low 3x --high 10x --min_rowsum 0.1]
#
# 【来源】 01_Projects/TST12086/code/12086.R（2023-03 至 07）：A 约 44-265 行，B 约 1095-1170 行，
#          C 参照 339、945 行。原代码按化合物逐个 gsub 改剂量名（150nM → 10x），这里由设计表一次给出。
# =============================================================================


# 步骤 0 · 加载包、读参数 ------------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理
  library(data.table)   # fread / fwrite
  library(pheatmap)     # 热图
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

opt <- parse_cli(list(design = NA_character_, out_dir = NA_character_, low = "3x", high = "10x", min_rowsum = 0.1))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

des <- fread(opt$design) %>% mutate(batch = as.character(batch))
# 列齐全，且每个 批次x细胞x化合物x剂量 只能出现一次
stopifnot(all(c("batch", "summarytable", "comparison", "cell", "compound", "dose") %in% names(des)),
          !anyDuplicated(des[, c("batch", "cell", "compound", "dose")]))


# 步骤 1 · 读成长表 ------------------------------------------------------------
# 一行 = 一个基因 x 设计表的一行；dPSI 为 NA 表示该对比里它不是 DSG

long <- des %>% group_by(summarytable) %>% group_modify(function(d, k) {    # 同一文件只读一次
  st <- fread(k$summarytable, data.table = FALSE)
  miss <- setdiff(paste0("dPSI_", d$comparison), names(st))
  if (length(miss)) stop(k$summarytable, ": missing columns ", paste(miss, collapse = ", "))
  map_dfr(seq_len(nrow(d)), function(i)
    tibble(geneSymbol = st$geneSymbol, dPSI = st[[paste0("dPSI_", d$comparison[i])]]) %>%
      bind_cols(d[i, c("batch", "cell", "compound", "dose")]))
}) %>% ungroup() %>% select(-summarytable)

# 画热图的小函数：不聚类（保持给定的行列顺序）；矩阵为空时跳过；超过 300 行不显示基因名
hm <- function(m, f, ...) {
  if (nrow(m) < 1 || ncol(m) < 1) return(invisible(NULL))
  pheatmap(m, cluster_rows = FALSE, cluster_cols = FALSE, fontsize = 9, fontsize_row = 6, show_rownames = nrow(m) <= 300,
           filename = f, width = max(5, 0.5 * ncol(m) + 3), height = min(40, max(5, 0.08 * nrow(m) + 2)), ...)
}


# 步骤 A · 按批次：基因 x 化合物 -----------------------------------------------
# 不是 DSG 的格子保持 NA（热图里画浅灰）

dir.create(file.path(opt$out_dir, "A_per_batch"), showWarnings = FALSE)
a_cnt <- long %>% filter(!is.na(dPSI)) %>% count(batch, cell, dose, compound, name = "nDSG")

for (g in split(long, list(long$batch, long$cell, long$dose), drop = TRUE)) {
  w <- g %>% filter(!is.na(dPSI)) %>% transmute(geneSymbol, compound, absdPSI = abs(dPSI)) %>%
    pivot_wider(names_from = compound, values_from = absdPSI) %>% column_to_rownames("geneSymbol")
  w <- w[order(-apply(w, 1, max, na.rm = TRUE)), , drop = FALSE]        # 按行最大值从大到小排
  tag <- sprintf("DSG_absdPSI_batch%s_%s_%s", g$batch[1], g$cell[1], g$dose[1])
  write.csv(w, file.path(opt$out_dir, "A_per_batch", paste0(tag, ".csv")), quote = FALSE)
  hm(as.matrix(w), file.path(opt$out_dir, "A_per_batch", paste0(tag, ".pdf")), main = tag, na_col = "grey95")
}
fwrite(a_cnt, file.path(opt$out_dir, "A_nDSG_per_batch_cell_dose_compound.csv"))


# 步骤 B · 按化合物跨批次 ------------------------------------------------------
# 与 A 不同：这里缺失记 0，并只保留行和 > min_rowsum 的基因（沿用原代码口径）

dir.create(file.path(opt$out_dir, "B_per_compound_across_batches"), showWarnings = FALSE)
b_sum <- list()
for (cp in unique(long$compound)) {
  g <- long %>% filter(compound == cp)
  if (n_distinct(g$batch) < 2) next                      # 只在一个批次跑过的化合物跳过

  # 列 = 细胞.剂量.批次
  w <- g %>% mutate(col = paste(cell, dose, paste0("batch", batch), sep = "."), absdPSI = abs(dPSI)) %>%
    filter(!is.na(absdPSI)) %>% select(geneSymbol, col, absdPSI) %>%
    pivot_wider(names_from = col, values_from = absdPSI, values_fill = 0) %>% column_to_rownames("geneSymbol")

  # 列顺序：细胞 → 高剂量在前 → 批次
  ord <- g %>% distinct(cell, dose, batch) %>% arrange(cell, desc(dose == opt$high), dose, batch) %>%
    mutate(col = paste(cell, dose, paste0("batch", batch), sep = ".")) %>% pull(col)
  ord <- ord[ord %in% colnames(w)]
  w <- w[, ord, drop = FALSE]

  # 行按第一列排序，再去掉信号很弱的基因
  w <- w[order(-w[[1]]), , drop = FALSE]
  w <- w[rowSums(w) > opt$min_rowsum, , drop = FALSE]

  f <- file.path(opt$out_dir, "B_per_compound_across_batches", paste0("compound_", cp, "_DSG_absdPSI_across_batches"))
  write.csv(w, paste0(f, ".csv"), quote = FALSE)
  hm(as.matrix(w), paste0(f, ".pdf"), main = cp)

  # 同一细胞、同一剂量下，批次两两比较 DSG 集合
  for (cd in split(g, list(g$cell, g$dose), drop = TRUE)) {
    bs <- sort(unique(cd$batch))
    if (length(bs) < 2) next
    for (p in combn(bs, 2, simplify = FALSE)) {
      s1 <- cd$geneSymbol[cd$batch == p[1] & !is.na(cd$dPSI)]
      s2 <- cd$geneSymbol[cd$batch == p[2] & !is.na(cd$dPSI)]
      b_sum[[length(b_sum) + 1]] <- tibble(compound = cp, cell = cd$cell[1], dose = cd$dose[1], batch_a = p[1], batch_b = p[2],
        n_a = length(s1), n_b = length(s2), shared = length(intersect(s1, s2)),
        jaccard = ifelse(length(union(s1, s2)) == 0, NA, length(intersect(s1, s2)) / length(union(s1, s2))))
    }
  }
}
fwrite(bind_rows(b_sum), file.path(opt$out_dir, "B_batch_pair_DSG_overlap.csv"))


# 步骤 C · 低剂量 DSG 是否被高剂量支持 -----------------------------------------
# 同批次、同细胞、同化合物内比较（定义见文件头【需要注意】）

c_tab <- long %>% filter(!is.na(dPSI), dose %in% c(opt$low, opt$high)) %>% distinct(batch, cell, compound, dose, geneSymbol) %>%
  group_by(batch, cell, compound) %>%
  summarise(n_low = sum(dose == opt$low), n_high = sum(dose == opt$high),
            n_low_supported_by_high = length(intersect(geneSymbol[dose == opt$low], geneSymbol[dose == opt$high])), .groups = "drop")
fwrite(c_tab, file.path(opt$out_dir, sprintf("C_%s_supported_by_%s.csv", opt$low, opt$high)))
print(c_tab)
