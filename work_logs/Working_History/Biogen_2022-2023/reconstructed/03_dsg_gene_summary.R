#!/usr/bin/env Rscript
# =============================================================================
# 03_dsg_gene_summary.R  --  多个对比汇总到基因层面的差异剪接基因 (DSG)
# =============================================================================
#
# 【目标】
#   事件层面的结果（一个基因很多行）收敛成"每个基因在每个对比里一行"，
#   从而比较化合物 x 剂量 x 细胞系之间的脱靶范围和重叠。
#   DSG = differentially spliced gene，差异剪接基因。
#
# 【在流程中的位置】
#   02_make_master_table.R  →  【03 本脚本】  →  04 3vs3 与 4vs4 比较
#                                              →  05 DEG x DSG
#                                              →  08 on-target 对 DSG 数
#                                              →  09 跨批次一致性、15 RASL 候选
#
# 【输入】 --in_dir 里的 filteredevents_<对比>_*.csv（02 的输出，或 DNAnexus 公用流程的输出）
#
# 【输出】 --out_dir，文件名都带阈值串 param
#   summarytable_minpadj_maxPdPSI_dPSI_*.csv   基因 x 对比 宽表（下游主要读它）
#   binary_*.csv                               0/1 矩阵：该基因在该对比中是不是 DSG
#   DSG_counts_*.pdf                           每个对比的 DSG 个数
#   UpSet_*.pdf                                对比之间 DSG 的重叠
#   scatter_<对比>_vs_reference.pdf            与参照药的 |dPSI| 散点（给了 --reference_regex 才画）
#
# 【步骤】
#   步骤 0  加载包、读参数
#   步骤 1  函数 gene_level()：事件 → 基因
#   步骤 2  逐个对比：按工具阈值过滤 → 收敛到基因 → 拼成宽表
#   步骤 3  派生 0/1 矩阵
#   步骤 4  画图：DSG 计数、UpSet、与参照药比较
#
# 【两条核心规则】
#   阈值（比 02 的预过滤更严）  rMATS |dPSI| >= 0.3；LeafCutter >= 0.25；
#                               MAJIQ 取 Cutoff_dPSI >= 0.3 的那批行
#   一个基因多个事件时          取 FDR 最小者（MAJIQ 用 1 - P(dPSI)），并列取 |dPSI| 最大；
#                               有 rMATS/LeafCutter 行时它们优先于只有 MAJIQ 的行
#
# 【用法】
#   Rscript 03_dsg_gene_summary.R --in_dir filt --out_dir dsg --reference_regex REF_CMPD_10x
#
# 【来源】 重建自 Down_stream_step6_plotting.R、plot_tools.R、R_code_raw_12188.R（2023-03 至 10），
#          收敛规则即原函数 minpdj_maxdPSI_FDR_qual（"09-28 all abs() ZG"）。
# =============================================================================


# 步骤 0 · 加载包、读命令行参数 ------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理与 ggplot2 作图
  library(data.table)   # fread / fwrite
  library(UpSetR)       # 多集合重叠图
  library(ggrepel)      # 散点图上不重叠的基因名标签
})

# 解析 --key value / --key=value（不依赖 optparse）。默认值为 NA 的参数必填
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

opt <- parse_cli(list(
  in_dir  = NA_character_,                  # 必填
  out_dir = NA_character_,                  # 必填
  pattern = "^filteredevents_.*\\.csv$",    # 哪些文件算一个对比
  thr_rm  = 0.3,                            # rMATS |dPSI| 阈值
  thr_lc  = 0.25,                           # LeafCutter |dPSI| 阈值
  thr_mj  = 0.3,                            # MAJIQ cutoff 阈值
  # Algorithm 列里的工具名；2023 年 DNAnexus 流程叫 rmats_turbo / majiq_v2，用参数覆盖
  alg_rm  = "rmats",
  alg_lc  = "leafcutter",
  alg_mj  = "majiq",
  reference_regex = ""                      # 参照药对比的列名正则，如 "REF_CMPD_10x_vs_"
))

dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

# 阈值串：拼进输出文件名，事后能看出用的什么参数
param <- sprintf("dPSIrm%s_dPSIlc%s_padj0.05_EdPSI%s_PdPSI0.9_M50", opt$thr_rm, opt$thr_lc, opt$thr_mj)


# 步骤 1 · 事件 → 基因 ---------------------------------------------------------
# 输入一个对比的事件表，返回每个基因一行：geneSymbol, FDR_equal, dPSI, Algorithm

gene_level <- function(tb) {
  tb %>%
    filter(geneSymbol != ".", !is.na(geneSymbol)) %>%              # 去掉没有基因注释的事件
    mutate(score = ifelse(Algorithm == opt$alg_mj, 1 - PdPSI, FDR),  # 统一成"越小越可信"
           absd = abs(dPSI)) %>%
    group_by(geneSymbol) %>%
    # 排序键：① 有 FDR 的行排前（即 rMATS/LeafCutter 优先）② score 小 ③ |dPSI| 大
    arrange(is.na(FDR), score, desc(absd), .by_group = TRUE) %>%
    slice(1) %>%                                                   # 每个基因只留第一行
    ungroup() %>%
    transmute(geneSymbol, FDR_equal = score, dPSI = absd, Algorithm)   # dPSI 此后都是绝对值
}


# 步骤 2 · 逐个对比过滤并拼宽表 ------------------------------------------------

files <- list.files(opt$in_dir, pattern = opt$pattern)
stopifnot(length(files) > 0)
# 从文件名取对比名：去掉 "filteredevents_" 前缀和 "_dPSI0.1_..." 后缀
short <- sub("_dPSI0\\.1_.*$", "", sub("^filteredevents_", "", files))

per <- map2(files, short, function(f, s) {
  tb <- fread(file.path(opt$in_dir, f))
  if (!"Cutoff_dPSI" %in% names(tb)) tb$Cutoff_dPSI <- NA_real_    # 没有 MAJIQ 时补空列

  t2 <- tb %>% filter((Algorithm == opt$alg_rm & abs(dPSI) >= opt$thr_rm) |
                      (Algorithm == opt$alg_lc & abs(dPSI) >= opt$thr_lc) |
                      (Algorithm == opt$alg_mj & Cutoff_dPSI >= opt$thr_mj))

  # 打印过滤前后的事件数和基因数，便于核对
  message(sprintf("%-55s events in %6d  pass %6d  genes %5d", s, nrow(tb), nrow(t2), n_distinct(t2$geneSymbol)))

  gene_level(t2) %>% rename_with(~ paste0(.x, "_", s), -geneSymbol)    # 列名加对比后缀
})

wide <- reduce(per, full_join, by = "geneSymbol")   # 任一对比中出现过的基因都保留
fwrite(wide, file.path(opt$out_dir, paste0("summarytable_minpadj_maxPdPSI_dPSI_", param, ".csv")))


# 步骤 3 · 0/1 矩阵 ------------------------------------------------------------
# 行 = 基因，列 = 对比；有 dPSI 值（即通过阈值）记 1

dpsi <- wide %>% select(geneSymbol, starts_with("dPSI_")) %>% column_to_rownames("geneSymbol")
colnames(dpsi) <- sub("^dPSI_", "", colnames(dpsi))
bin <- (!is.na(as.matrix(dpsi))) * 1L
fwrite(as.data.frame(bin) %>% rownames_to_column("gene"), file.path(opt$out_dir, paste0("binary_", param, ".csv")))


# 步骤 4 · 画图 ----------------------------------------------------------------

## 4a. 每个对比的 DSG 个数（按个数排序的横向柱图）
cnt <- tibble(comparison = colnames(bin), nDSG = colSums(bin)) %>%
  mutate(comparison = fct_reorder(comparison, nDSG))
g <- ggplot(cnt, aes(comparison, nDSG)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = nDSG), hjust = -0.2, size = 3) +
  coord_flip() +
  labs(x = NULL, y = "Number of differentially spliced genes", title = param) +
  theme_bw()
ggsave(file.path(opt$out_dir, paste0("DSG_counts_", param, ".pdf")), g, width = 8, height = 0.25 * nrow(cnt) + 2)

## 4b. 脱靶基因在对比之间的重叠（至少两个对比才画）
if (ncol(bin) >= 2) {
  pdf(file.path(opt$out_dir, paste0("UpSet_", param, ".pdf")), width = 12, height = 7, onefile = FALSE)
  print(upset(as.data.frame(bin), nsets = min(ncol(bin), 40), order.by = "freq", nintersects = 40))
  dev.off()
}

## 4c. 每个对比 vs 参照药（如内部化合物对 risdiplam 同剂量倍数）
## x = 参照药的 |dPSI|，y = 本对比的 |dPSI|；某一侧不是 DSG 记 0
if (nzchar(opt$reference_regex)) {
  ref_col <- grep(opt$reference_regex, colnames(dpsi), value = TRUE)[1]   # 匹配到多个时取第一个
  for (cc in setdiff(colnames(dpsi), ref_col)) {
    d <- tibble(gene = rownames(dpsi), x = dpsi[[ref_col]], y = dpsi[[cc]]) %>%
      filter(!(is.na(x) & is.na(y))) %>%                                  # 两边都不是 DSG 的不画
      mutate(across(c(x, y), ~ replace_na(.x, 0)))
    p <- ggplot(d, aes(x, y)) +
      geom_abline(linetype = 2, colour = "grey60") +                      # y = x 对角线
      geom_point(alpha = 0.6) +
      geom_text_repel(aes(label = gene), size = 2.5, max.overlaps = 30) +
      labs(x = paste0("|dPSI| ", ref_col), y = paste0("|dPSI| ", cc), title = "Gene-level |dPSI| (0 = not a DSG)") +
      theme_bw()
    ggsave(file.path(opt$out_dir, paste0("scatter_", cc, "_vs_reference.pdf")), p, width = 7, height = 6)
  }
}
