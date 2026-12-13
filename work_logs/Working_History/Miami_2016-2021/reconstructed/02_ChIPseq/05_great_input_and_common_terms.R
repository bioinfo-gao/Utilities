#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 05  --  GREAT 网页工具前后的两个本地步骤
# =============================================================================
#
# 【目标】
#   p53 ChIP-seq（CP-A 细胞，ABS vs ABS + 2-HOBA；ZG 2022-12 为 C. Gokulan 写的方法）：
#   找两个样本共同富集的 GO 生物过程。
#   GREAT = Genomic Regions Enrichment of Annotations Tool（按基因组区域做富集）。
#
# 【在流程中的位置】
#   DiffBind 报告 → 【05 beds】 → great.stanford.edu（人工上传、导出表格）
#                → 【05 common】 → 共同通路表与点图
#
# 【两种模式】
#   beds    输入 DiffBind 报告 csv（seqnames, start, end, Fold=log2）
#           输出 <prefix>_up_1.5fold.bed 与 _down_1.5fold.bed
#   common  输入两个样本的 GREAT 导出表
#           输出两者 HyperFdrQ 都 < 0.05 的条目表和点图
#
# 【步骤】
#   步骤 0  加载包、判断模式
#   步骤 A  beds：按倍数切上下调峰
#   步骤 B  common：读 GREAT 表、取共同显著条目、作图
#
# 【口径】  上调峰 = 至少 1.5 倍升高。1.5 倍之前是否先按 FDR 过滤，方法里没写，
#   所以 --fdr 默认 1（不过滤）。下调峰当时也做了，GREAT 无富集。
#
# 【用法】
#   Rscript 05_great_input_and_common_terms.R beds   <diffbind_report.csv> <out_prefix> [--fdr 1]
#   Rscript 05_great_input_and_common_terms.R common <great_A.tsv> <great_B.tsv> <out_prefix> [labelA labelB]
#
# 【来源】 "Figure legends and methods_ChIP_ seq_James_by_ZG.docx"：FastQC 0.11.4 /
#   MultiQC 1.7 → BWA 0.7.17 (SE, hg38) → MACS2 2.1.1（对 mock）→ DiffBind 1.20 →
#   ChIPQC 1.18.2 → goldmine 1.0 → GREAT
# =============================================================================


# 步骤 0 · 加载包与模式 --------------------------------------------------------

suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
})

a <- commandArgs(TRUE)
mode <- a[1]

if (mode == "beds") {

  # 步骤 A · 生成 GREAT 输入 BED ----------------------------------------------

  d <- fread(a[2])
  out <- a[3]
  fdr <- if ("--fdr" %in% a) as.numeric(a[which(a == "--fdr") + 1]) else 1
  if (fdr < 1) d <- d[FDR < fdr]
  lf <- log2(1.5)                                   # Fold 列是 log2 值

  for (dir in c("up", "down")) {
    s <- if (dir == "up") d[Fold >= lf] else d[Fold <= -lf]
    fwrite(s[, .(seqnames, start = start - 1L, end, name = paste0("peak", seq_len(.N)), score = round(Fold, 3))],
           sprintf("%s_%s_1.5fold.bed", out, dir), sep = "\t", col.names = FALSE)   # DiffBind 1-based → BED 0-based
    message(sprintf("%s: %d peaks (|log2 Fold| >= %.3f)", dir, nrow(s), lf))
  }

} else if (mode == "common") {

  # 步骤 B · 两样本共同富集条目 -----------------------------------------------

  # 读 GREAT 导出表：'#' 开头是注释，但表头行本身可能也以 '# ' 开头
  rd <- function(f) {
    L <- readLines(f)
    h <- grep("HyperFdrQ", L)[1]                    # 含 HyperFdrQ 的那行就是表头
    stopifnot(!is.na(h))
    fread(text = c(sub("^# ?", "", L[h]), L[(h + 1):length(L)][!grepl("^#", L[(h + 1):length(L)])]), sep = "\t")
  }
  A <- rd(a[2])
  B <- rd(a[3])
  out <- a[4]
  la <- if (length(a) >= 6) a[5] else "A"           # 样本标签
  lb <- if (length(a) >= 6) a[6] else "B"

  # 按条目 ID / 描述对齐；富集倍数列有就带上
  key <- intersect(c("ID", "Desc"), names(A))
  m <- merge(A[, c(key, "HyperFdrQ", "HyperFoldEnrich"[("HyperFoldEnrich" %in% names(A))], "RegionFoldEnrich"[("RegionFoldEnrich" %in% names(A))]), with = FALSE],
             B[, c(key, "HyperFdrQ"), with = FALSE], by = key, suffixes = paste0("_", c(la, lb)))
  m <- m[get(paste0("HyperFdrQ_", la)) < 0.05 & get(paste0("HyperFdrQ_", lb)) < 0.05]   # 两边都显著
  setorderv(m, paste0("HyperFdrQ_", la))
  fwrite(m, paste0(out, "_common_terms_HyperFdrQ0.05.csv"))
  message(sprintf("terms: %s %d, %s %d, common (HyperFdrQ < 0.05 in both) %d", la, nrow(A), lb, nrow(B), nrow(m)))

  # 点图：点的大小和颜色都表示 -log10(q)
  if (nrow(m)) {
    lg <- melt(m[, c("Desc", paste0("HyperFdrQ_", c(la, lb))), with = FALSE], id.vars = "Desc", variable.name = "sample", value.name = "q")
    lg[, sample := sub("^HyperFdrQ_", "", sample)]
    lg[, Desc := factor(Desc, levels = rev(unique(m$Desc)))]
    g <- ggplot(lg, aes(sample, Desc, size = -log10(q), colour = -log10(q))) +
      geom_point() +
      theme_bw() +
      labs(x = NULL, y = NULL, title = "GO BP terms with GREAT HyperFdrQ < 0.05 in both samples")
    ggsave(paste0(out, "_common_terms.pdf"), g, width = 8, height = 0.22 * nrow(m) + 2, limitsize = FALSE)
  }

} else stop("mode must be beds or common")
