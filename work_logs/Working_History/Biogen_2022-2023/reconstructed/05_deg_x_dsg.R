#!/usr/bin/env Rscript
# =============================================================================
# 05_deg_x_dsg.R  --  差异表达 (DEG) 与差异剪接 (DSG) 联合解释
# =============================================================================
#
# 【目标】
#   回答：某个基因表达变化能不能用剪接变化解释？
#   典型机制：纳入 poison exon（带提前终止密码子的外显子）
#             → NMD（nonsense-mediated decay，无义介导的 mRNA 降解）→ mRNA 下降。
#
# 【在流程中的位置】
#   表达分析（16 → 17，或 QuickOmics 导出）──┐
#                                             ├→ 【05 本脚本】
#   03_dsg_gene_summary.R 的宽表 ────────────┘
#
# 【输入】
#   --deg    DEG 长表，列 Gene.Name, test, logFC, P.Value, Adj.P.Value（每基因每比较一行；
#            QuickOmics/limma 导出，或把 DESeq2 结果改成这些列名）
#   --dsg    summarytable_minpadj_maxPdPSI_dPSI_*.csv（03 的输出）
#   --map    两列 tsv：deg_test <TAB> dsg_comparison（两套系统的对比名不同，需人工对应）
#   --genes  可选，关注基因，逗号分隔（如 HTT,MSH3,FOXM1）
#
# 【输出】 --out_dir
#   DEG_x_DSG_all_comparisons.csv   每基因每对比一行，带分类
#   DEG_x_DSG_counts.csv            每对比各类基因数
#   genes_of_interest.csv           关注基因（给了 --genes 才有）
#   DSG_dPSI_vs_logFC.pdf           DSG 的剪接幅度对表达变化
#
# 【步骤】
#   步骤 0  加载包、读参数
#   步骤 1  读三张表
#   步骤 2  逐个对比：DEG 与 DSG 按基因合并、分类
#   步骤 3  写表
#   步骤 4  画图
#
# 【分类口径】
#   is_DEG         Adj.P.Value < 0.05 且 |logFC| >= 1（--fdr、--lfc 可改）
#   is_DSG         03 宽表里有 dPSI 值
#   NMD_candidate  是 DSG 且表达下降（logFC < 0, Adj.P < 0.05，不要求 |logFC| >= 1）
#
# 【用法】
#   Rscript 05_deg_x_dsg.R --deg deg_long.tsv --dsg dsg/summarytable_*.csv \
#           --map deg2dsg.tsv --genes HTT,MSH3,FOXM1 --out_dir dx
#
# 【来源】 tmp_DEG_DSG.R（HTT/MSH3/FOXM1 查询，2023-08）、quickOmics.R（TST12188 DEG 重分析，2023-09）
# =============================================================================


# 步骤 0 · 加载包、读命令行参数 ------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # 表格整理与作图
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

o <- parse_cli(list(
  deg     = NA_character_,
  dsg     = NA_character_,
  map     = NA_character_,
  genes   = "",
  out_dir = NA_character_,
  fdr     = 0.05,
  lfc     = 1               # log2 尺度，即 2 倍
))
dir.create(o$out_dir, recursive = TRUE, showWarnings = FALSE)


# 步骤 1 · 读入 ----------------------------------------------------------------

deg <- fread(o$deg)
dsg <- fread(o$dsg)
mp <- fread(o$map, header = FALSE, col.names = c("deg_test", "dsg_comparison"))
goi <- if (nzchar(o$genes)) strsplit(o$genes, ",")[[1]] else character()    # goi = 关注基因


# 步骤 2 · 逐对比合并与分类 ----------------------------------------------------
# mp 的每一行处理一次，结果纵向拼接

all <- pmap_dfr(mp, function(deg_test, dsg_comparison) {

  # 该比较的表达结果
  d <- deg %>% filter(test == deg_test) %>% select(Gene.Name, logFC, P.Value, Adj.P.Value)

  # 该对比的剪接列（列名形如 dPSI_<对比>），去掉后缀后只留 DSG
  s <- dsg %>%
    select(geneSymbol, ends_with(paste0("_", dsg_comparison))) %>%
    rename_with(~ sub(paste0("_", dsg_comparison, "$"), "", .x)) %>%
    filter(!is.na(dPSI))

  # full_join：只在一边出现的基因也保留
  full_join(d, s, by = c("Gene.Name" = "geneSymbol")) %>%
    mutate(comparison = dsg_comparison,
           is_DEG = !is.na(Adj.P.Value) & Adj.P.Value < o$fdr & abs(logFC) >= o$lfc,
           is_DSG = !is.na(dPSI),
           class = case_when(is_DEG & is_DSG ~ "DEG+DSG",
                             is_DEG          ~ "DEG only",
                             is_DSG          ~ "DSG only",
                             TRUE            ~ "neither"),
           NMD_candidate = is_DSG & !is.na(logFC) & logFC < 0 & Adj.P.Value < o$fdr)
})


# 步骤 3 · 写表 ----------------------------------------------------------------

fwrite(all, file.path(o$out_dir, "DEG_x_DSG_all_comparisons.csv"))

summ <- all %>% count(comparison, class) %>% pivot_wider(names_from = class, values_from = n, values_fill = 0)
fwrite(summ, file.path(o$out_dir, "DEG_x_DSG_counts.csv"))
print(summ)

if (length(goi)) fwrite(all %>% filter(Gene.Name %in% goi), file.path(o$out_dir, "genes_of_interest.csv"))


# 步骤 4 · 画图 ----------------------------------------------------------------
# 只画 DSG：横轴剪接变化幅度，纵轴表达变化；落在 0 线下方 = 剪接改变且表达下降

p <- ggplot(all %>% filter(is_DSG, !is.na(logFC)), aes(dPSI, logFC, colour = is_DEG)) +
  geom_point(alpha = 0.6) +
  facet_wrap(~ comparison) +
  geom_hline(yintercept = 0, linetype = 2) +
  labs(x = "|dPSI| (gene level)", y = "log2 fold change", title = "Expression change of differentially spliced genes") +
  theme_bw()
ggsave(file.path(o$out_dir, "DSG_dPSI_vs_logFC.pdf"), p, width = 12, height = 9)
