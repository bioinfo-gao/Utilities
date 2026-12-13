#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 05  --  LOLA：差异开放区域与公共区域集合的富集
# =============================================================================
#
# 【目标】
#   问：差异 ATAC 区域和哪些已知蛋白的结合位点重叠得异常多？
#   LOLA = Locus Overlap Analysis（基因组区域重叠富集，Moro/Malek 项目 2021）。
#
# 【在流程中的位置】
#   02 的差异峰（BED） → 【05 本脚本】
#
# 【输入】
#   $1  query_regions.bed     差异峰
#   $2  universe_peaks.bed    背景（全部检验过的峰）
#   $3  LOLACore/mm10 数据库目录
#   $4  输出目录
#
# 【输出】  LOLA_all_results.tsv，LOLA_qValue_lt_0.05.tsv
#
# 【步骤】  读区域 → 载入数据库 → runLOLA → 按 q 排序写出
#
# 【判读】（邮件里的约定）
#   先按 qValue < 0.05 过滤，再看 antibody、cellType、description 三列；
#   filename 列给出 GEO 来源（如 GSE41317）。
#   注意 LOLA 检出的是"结合在这些序列上的蛋白"，不一定是转录因子
#   （所以 72 h 出现 cohesin：Stag1/Stag2/Smc3/Rad21）。
#
# 【背景口径】  universe = 全部检验过的峰（重建：邮件未明说）
# 【测试状态】  本机没装 LOLA，只做过语法检查，没有实际运行
#
# 【用法】  Rscript 05_lola_region_enrichment.R query.bed universe.bed LOLACore/mm10 out
#
# 【来源】 邮件 2021-05-06/07（Lily Wang）、2021-09-16（ZG）
# =============================================================================


suppressPackageStartupMessages({
  library(LOLA)
  library(GenomicRanges)
  library(data.table)
})


# 步骤 1 · 读区域 --------------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[4]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
rd <- function(f) {
  x <- fread(f, header = FALSE)
  GRanges(x$V1, IRanges(x$V2 + 1, x$V3))
}
q <- rd(a[1])
u <- rd(a[2])
u <- reduce(c(u, q))                                         # LOLA 要求 query 必须包含在 universe 内


# 步骤 2 · 富集 ----------------------------------------------------------------

db <- loadRegionDB(a[3])                                     # LOLACore mm10: codex, cistrome_cistrome, encode_tfbs 等
res <- runLOLA(GRangesList(query = q), u, db, cores = 4)
res <- res[order(qValue)]


# 步骤 3 · 写出 ----------------------------------------------------------------

fwrite(res, file.path(out, "LOLA_all_results.tsv"), sep = "\t")
sig <- res[qValue < 0.05, .(collection, antibody, cellType, treatment, description, filename, oddsRatio, pValueLog, qValue, support)]
fwrite(sig, file.path(out, "LOLA_qValue_lt_0.05.tsv"), sep = "\t")
message("significant region sets (q < 0.05): ", nrow(sig), " ; by collection: ", paste(names(table(sig$collection)), table(sig$collection), collapse = ", "))
