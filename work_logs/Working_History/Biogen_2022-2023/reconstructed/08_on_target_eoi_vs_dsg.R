#!/usr/bin/env Rscript
# =============================================================================
# 08_on_target_eoi_vs_dsg.R  --  on-target 效果对 off-target 数量
# =============================================================================
#
# 【目标】
#   每个对比并排看两件事：目标事件（eoi = event of interest）的 dPSI 有多强，
#   以及脱靶的 DSG 有多少。好的化合物/剂量 = on-target 强而 DSG 少。
#   目标事件默认是 HTT Ex49N 跳过型连接 chr4:3212709-3213958（hg38）。
#
# 【在流程中的位置】
#   02 的 *_master_table.csv（目标事件）──┐
#                                         ├→ 【08 本脚本】
#   03 的 binary_*.csv（DSG 个数）────────┘
#
# 【输入】
#   --master_dir  各对比的 master table 所在目录
#   --binary      03 的 binary_*.csv
#   可选 --junction chr4:3212709-3213958  --algorithm leafcutter  --sign negative|positive|any
#
# 【输出】 --out_dir
#   eoi_dPSI_vs_nDSG.csv   每个对比一行
#   eoi_dPSI_vs_nDSG.pdf   三栏对齐图：标签 | 目标事件 dPSI | DSG 个数
#
# 【步骤】
#   步骤 0  加载包、读参数
#   步骤 1  两个工具函数：连接匹配、剂量标签
#   步骤 2  从每个 master table 取目标连接的 dPSI
#   步骤 3  数 DSG，与步骤 2 合并
#   步骤 4  画三栏图
#
# 【取值口径】
#   只取 LeafCutter、目标连接、dPSI < 0 的行（处理后跳过型连接减少 = 外显子纳入增加），
#   每个对比取最负的一条。剂量统一成 5 位数 nM（00300nM），这样按标签排序即按剂量排序。
#
# 【与原代码的差别】
#   连接 / 工具 / 方向改为参数；连接按数值匹配（原代码按字面串 grep）；
#   没有目标行的对比保留为 NA（原代码在 merge 时静默丢掉）；化合物编号不再写死。
#
# 【用法】
#   Rscript 08_on_target_eoi_vs_dsg.R --master_dir filt --binary dsg/binary_*.csv --out_dir eoi
#
# 【来源】 01_Projects/TST12188/code/R_code_raw_12188.R 约 727-960 行（"eoi" 段，2023）
# =============================================================================


# 步骤 0 · 加载包、读命令行参数 ------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理、字符串匹配、作图
  library(data.table)   # fread / fwrite
  library(gridExtra)    # grid.arrange：三个图并排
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

opt <- parse_cli(list(master_dir = NA_character_, binary = NA_character_, out_dir = NA_character_,
                      pattern = "_master_table\\.csv$", junction = "chr4:3212709-3213958",
                      algorithm = "leafcutter", sign = "negative"))
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

# 把 "chr4:3212709-3213958" 拆成染色体、起点、终点
j <- str_match(opt$junction, "^(chr[^:]+):(\\d+)-(\\d+)$")
stopifnot(!is.na(j[1]))
j_chr <- j[2]
j_s <- as.numeric(j[3])
j_e <- as.numeric(j[4])


# 步骤 1 · 工具函数 ------------------------------------------------------------

# Event_info 里任一 "chr:起-止" 或 "chr:起:止" 等于目标连接则返回 TRUE
has_junction <- function(info) {
  m <- str_match_all(info, "(chr[A-Za-z0-9_]+):(\\d+)[-:](\\d+)")
  vapply(m, function(x) any(x[, 2] == j_chr & as.numeric(x[, 3]) == j_s & as.numeric(x[, 4]) == j_e), TRUE)
}

# 剂量标签统一："..._300nM_..." → "00300nM"，"..._1.5uM_..." → "01500nM"；没有剂量的原样返回
dose_label <- function(cmp) {
  vapply(cmp, function(x) {
    m <- str_match(x, "(?i)([0-9.]+)\\s*(nM|uM)")
    if (is.na(m[1])) return(x)
    nm <- as.numeric(m[2]) * ifelse(tolower(m[3]) == "um", 1000, 1)
    sub(m[1], sprintf("%05dnM", round(nm)), x, fixed = TRUE)
  }, "", USE.NAMES = FALSE)
}


# 步骤 2 · 每个对比的目标事件 dPSI ---------------------------------------------

files <- list.files(opt$master_dir, pattern = opt$pattern, full.names = TRUE)
stopifnot(length(files) > 0)

eoi <- map_dfr(files, function(f) {
  cmp <- sub(opt$pattern, "", basename(f))                        # 文件名 → 对比名
  tb <- fread(f, select = c("geneSymbol", "Algorithm", "dPSI", "FDR", "Event_info"))

  # 指定工具 + 目标连接 + 指定方向
  hit <- tb %>% filter(Algorithm == opt$algorithm, !is.na(Event_info), has_junction(Event_info))
  hit <- switch(opt$sign, negative = filter(hit, dPSI < 0), positive = filter(hit, dPSI > 0), any = hit)

  # 没找到也保留一行 NA，便于看出哪些对比缺失
  if (nrow(hit) == 0) return(tibble(comparison = cmp, n_rows = 0L, dPSI_eoi = NA_real_, FDR_eoi = NA_real_))

  best <- if (opt$sign == "positive") which.max(hit$dPSI) else which.max(abs(hit$dPSI))
  tibble(comparison = cmp, n_rows = nrow(hit), dPSI_eoi = hit$dPSI[best], FDR_eoi = hit$FDR[best])
})


# 步骤 3 · DSG 个数并合并 ------------------------------------------------------

bin <- fread(opt$binary, data.table = FALSE)
ndsg <- tibble(comparison = colnames(bin)[-1], nDSG = colSums(bin[, -1, drop = FALSE]))   # 第 1 列是基因名

res <- full_join(eoi, ndsg, by = "comparison") %>% mutate(label = dose_label(comparison)) %>% arrange(label)

# 两个输入的对比名对不上时提示（多半是命名不一致）
unmatched <- setdiff(union(eoi$comparison, ndsg$comparison), intersect(eoi$comparison, ndsg$comparison))
if (length(unmatched)) message("comparisons present in only one input (check names): ", paste(unmatched, collapse = ", "))

fwrite(res, file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.csv"))
message(sprintf("%d comparisons; eoi found in %d; %s", nrow(res), sum(!is.na(res$dPSI_eoi)), opt$junction))


# 步骤 4 · 三栏对齐图 ----------------------------------------------------------
# 三个图用同一个因子顺序，coord_flip 后每一行对应同一个对比

res$label <- factor(res$label, levels = rev(res$label))
# 右两栏不重复画标签
th <- theme_bw() + theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), axis.title.y = element_blank())

p1 <- ggplot(res, aes(label, 1)) +                      # 左栏：只放文字标签
  geom_text(aes(label = label), hjust = 1, size = 3) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 1.05)) +
  theme_void()
p2 <- ggplot(res, aes(label, dPSI_eoi)) +               # 中栏：on-target dPSI
  geom_col(fill = "firebrick", na.rm = TRUE) +
  coord_flip() +
  th +
  labs(y = paste0("dPSI at ", opt$junction))
p3 <- ggplot(res, aes(label, nDSG)) +                   # 右栏：off-target 基因数
  geom_col(fill = "steelblue") +
  geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() +
  th +
  labs(y = "Number of DSGs") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15)))

pdf(file.path(opt$out_dir, "eoi_dPSI_vs_nDSG.pdf"), width = 12, height = 0.25 * nrow(res) + 2)
grid.arrange(p1, p2, p3, ncol = 3, widths = c(3 / 9, 2 / 9, 5 / 9))
invisible(dev.off())
