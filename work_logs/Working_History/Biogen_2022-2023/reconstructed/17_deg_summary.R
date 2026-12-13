#!/usr/bin/env Rscript
# =============================================================================
# 17_deg_summary.R  --  从 RNASequest / QuickOmics 结果汇总差异表达基因
# =============================================================================
#
# 【目标】
#   把"基因 x 比较"的长表整理成：每个比较的上下调个数、跨比较的 logFC 宽表、
#   0/1 矩阵、重叠图，以及关注基因（默认 HTT, SMN1, SMN2）在所有比较里的值。
#
# 【在流程中的位置】
#   16 (RNASequest) → QuickOmics 对象 → 【17 本脚本】
#   与剪接联合解释见 05_deg_x_dsg.R
#
# 【输入】 位置参数
#   $1  results.RData（取其中 results_long、ProteinGeneName 两个对象）
#       或 long.tsv（列 UniqueID, test, logFC, Adj.P.Value）
#   $2  gene_map.tsv（列 UniqueID, Gene.Name）；用 RData 时填 "-"
#   $3  输出目录
#   $4  可选 关注基因，默认 HTT,SMN1,SMN2
#   $5  可选 padj 阈值，默认 0.05
#   $6  可选 |logFC| 阈值，默认 0.585（1.5 倍）
#
# 【输出】 deg_counts.tsv, deg_logFC_wide.csv, deg_binary.csv,
#          genes_of_interest.csv, deg_upset.pdf
#
# 【步骤】
#   步骤 1  读参数和数据
#   步骤 2  筛显著基因并计数
#   步骤 3  logFC 宽表与 0/1 矩阵
#   步骤 4  关注基因、重叠图
#
# 【来源】 quickOmics.R、12145.R
# =============================================================================


# 步骤 1 · 参数与输入 ----------------------------------------------------------

a <- commandArgs(TRUE)
stopifnot(length(a) >= 3)
genes <- strsplit(if (length(a) >= 4) a[4] else "HTT,SMN1,SMN2", ",")[[1]]
padj <- as.numeric(if (length(a) >= 5) a[5] else 0.05)
lfc <- as.numeric(if (length(a) >= 6) a[6] else 0.585)

if (grepl("\\.RData$", a[1], ignore.case = TRUE)) {
  e <- new.env()                       # 载入到独立环境，避免污染工作区
  load(a[1], e)
  d <- as.data.frame(e$results_long)
  map <- as.data.frame(e$ProteinGeneName)
} else d <- read.delim(a[1])
if (a[2] != "-") map <- read.delim(a[2])      # 给了 gene_map 就用它
stopifnot(all(c("UniqueID", "test", "logFC", "Adj.P.Value") %in% names(d)), all(c("UniqueID", "Gene.Name") %in% names(map)))

dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
out <- function(f) file.path(a[3], f)         # 拼输出路径


# 步骤 2 · 显著基因与计数 ------------------------------------------------------

tests <- unique(as.character(d$test))                          # 所有比较名
sig <- d[which(d$Adj.P.Value < padj & abs(d$logFC) > lfc), ]   # which() 顺带丢掉 NA
counts <- data.frame(comparison = tests,
  tested = sapply(tests, function(t) sum(d$test == t & !is.na(d$Adj.P.Value))),   # 实际检验了多少
  up     = sapply(tests, function(t) sum(sig$test == t & sig$logFC > 0)),
  down   = sapply(tests, function(t) sum(sig$test == t & sig$logFC < 0)))
write.table(counts, out("deg_counts.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)


# 步骤 3 · 宽表与 0/1 矩阵 -----------------------------------------------------
# 只含至少在一个比较中显著的基因；不显著的格子是 NA

ids <- unique(as.character(sig$UniqueID))
wide <- sapply(tests, function(t) {
  s <- sig[sig$test == t, ]
  s$logFC[match(ids, s$UniqueID)]
})
wide <- matrix(wide, nrow = length(ids), dimnames = list(NULL, tests))   # 只有 1 个基因时也保持矩阵
ann <- data.frame(UniqueID = ids, Gene.Name = map$Gene.Name[match(ids, map$UniqueID)])
write.csv(cbind(ann, wide), out("deg_logFC_wide.csv"), row.names = FALSE)

bin <- 1 * !is.na(wide)
write.csv(cbind(ann, bin), out("deg_binary.csv"), row.names = FALSE)


# 步骤 4 · 关注基因与重叠图 ----------------------------------------------------

# 关注基因：所有比较的值都列出，不管显不显著
g <- d[d$UniqueID %in% map$UniqueID[map$Gene.Name %in% genes], c("UniqueID", "test", "logFC", "Adj.P.Value")]
g$Gene.Name <- map$Gene.Name[match(g$UniqueID, map$UniqueID)]
write.csv(g, out("genes_of_interest.csv"), row.names = FALSE)

if (length(tests) > 1 && length(ids) && requireNamespace("UpSetR", quietly = TRUE)) {
  pdf(out("deg_upset.pdf"), width = 10, height = 6, onefile = FALSE)
  print(UpSetR::upset(as.data.frame(bin, check.names = FALSE), nsets = length(tests), order.by = "freq"))
  invisible(dev.off())
} else message("UpSet plot skipped (one comparison, no DEG, or UpSetR missing)")

print(counts, row.names = FALSE)
