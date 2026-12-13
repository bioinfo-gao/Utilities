#!/usr/bin/env Rscript
# =============================================================================
# 14_dose_fold_over_ic50.R  --  名义剂量换算成"实际是 IC50 的几倍"
# =============================================================================
#
# 【目标】
#   两种细胞用同一个名义剂量 (nM)，但各自的 IC50 不同，实际倍数差很多
#   （例：12 nM 在 iPSC 是 1.12x，在 NGN2 是 3.97x）。
#   所以跨细胞比较应按实际倍数分组，而不是按 nM。
#
# 【在流程中的位置】
#   实验设计表 → 【本脚本】 → 决定 03 / 09 里哪些对比放在一起看
#
# 【输入】 design.csv，列：compound, dose_nM, 每种细胞一列 ic50_<cell>
# 【输出】 out.csv，每个 化合物x剂量x细胞 一行：fold（两位小数）与 fold_bin
#
# 【步骤】
#   步骤 1  函数 fold_table()：宽表转长表，算倍数并分档
#   步骤 2  自测（幻灯片上的 14 个倍数）
#   步骤 3  处理用户的设计表
#
# 【分档】  ~1x / ~3x / ~10x / >~17x；界限取几何中点，是我定的，不是幻灯片上的
#
# 【用法】
#   Rscript 14_dose_fold_over_ic50.R design.csv out.csv
#   Rscript 14_dose_fold_over_ic50.R --selftest
#
# 【来源】 HTT_OT_20221122_ZG.pptx 第 3 页 "RNA-seq Study #1"
#          （CRL/内部 HTRF IC50，内部 iPSC 与 NGN2 qPCR IC50，约 3x 与 10x 两档剂量）
# =============================================================================


suppressPackageStartupMessages(library(tidyverse))   # tidyr 长宽表转换、tribble


# 步骤 1 · 计算倍数 ------------------------------------------------------------

fold_table <- function(d) {
  d %>%
    # 每个 ic50_<cell> 列变成一行
    pivot_longer(starts_with("ic50_"), names_to = "cell", names_prefix = "ic50_", values_to = "ic50_nM") %>%
    mutate(fold = round(dose_nM / ic50_nM, 2),                 # 两位小数，与幻灯片一致
           fold_bin = cut(fold, c(0, sqrt(3), sqrt(30), sqrt(300), Inf), labels = c("~1x", "~3x", "~10x", ">~17x"), right = FALSE))
}


# 步骤 2 · 自测 ----------------------------------------------------------------

a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  # 数字抄自幻灯片（化合物名已去掉）：剂量、iPSC IC50、NGN2 IC50、预期倍数
  d <- tribble(~compound, ~dose_nM, ~ic50_iPSC, ~ic50_NGN2,
               "cpdA", 12, 10.75, 3.023,  "cpdA", 40, 10.75, 3.023,
               "cpdB", 45, 14.14, 7.6185, "cpdB", 150, 14.14, 7.6185,
               "cpdC", 261, 101.5, 65.19, "cpdC", 870, 101.5, 65.19,
               "cpdD", 300, 81.68, 68.31)
  exp <- c(1.12, 3.97, 3.72, 13.23, 3.18, 5.91, 10.61, 19.69, 2.57, 4.00, 8.57, 13.35, 3.67, 4.39)
  r <- fold_table(d)
  print(r, n = Inf)
  stopifnot(isTRUE(all.equal(r$fold, exp)))
  cat("selftest PASSED (14/14 slide folds reproduced)\n")
  quit(status = 0)
}


# 步骤 3 · 处理输入文件 --------------------------------------------------------

stopifnot(length(a) == 2)
r <- fold_table(read.csv(a[1], check.names = FALSE))
write.csv(r, a[2], row.names = FALSE)
print(r, n = Inf)
