#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 05  --  R 内做 GSEA（fgsea + msigdbr）
# =============================================================================
#
# 【目标】  Moro/Malek IL-2 项目（2021）用的富集分析版本
#
# 【在流程中的位置】
#   02_deseq2_two_group.R 的结果 CSV → 【05 本脚本】
#   与 03_gsea_preranked.sh 二选一
#
# 【输入】
#   $1  DE.csv，需含 gene_name, stat（DESeq2 Wald 统计量）
#   $2  输出目录
#   $3  物种，默认 "Mus musculus"
#   $4  基因集集合，逗号分隔，默认 C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7
#
# 【输出】  每个集合：fgsea_<集合>.csv，_top.pdf（FDR<0.25 前 20），_enrichment_top1.pdf
#
# 【步骤】
#   步骤 1  读 DE 表，做排序向量
#   步骤 2  函数 get_sets()：从 msigdbr 取基因集
#   步骤 3  逐个集合：fgsea → 写表 → 作图
#
# 【哪些有原始依据】
#   基因集选择与"按 t 统计量排序"来自 ZG 的方法段 fsea-and-msigdbr.docx 和
#   Lily Wang 2021-04-22 的意见。没有保存：nperm / minSize / maxSize 和作图代码，
#   这里用 fgsea 默认值（重建）。
#
# 【用法】
#   Rscript 05_fgsea_msigdbr.R <DE.csv> <out_dir> [species] [sets]
# =============================================================================


suppressPackageStartupMessages({
  library(fgsea)       # 快速 GSEA
  library(msigdbr)     # MSigDB 基因集
  library(ggplot2)
})


# 步骤 1 · 参数与排序向量 ------------------------------------------------------

a <- commandArgs(TRUE)
de <- read.csv(a[1], stringsAsFactors = FALSE)
out <- a[2]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
species <- if (length(a) >= 3) a[3] else "Mus musculus"
sets <- strsplit(if (length(a) >= 4) a[4] else "C2:CGP,C2:CP,C3:TFT:GTRD,C3:TFT:TFT_Legacy,C7", ",")[[1]]

de <- de[!is.na(de$stat) & !is.na(de$gene_name) & de$gene_name != "", ]
de <- de[order(-abs(de$stat)), ]
de <- de[!duplicated(de$gene_name), ]                  # 同名基因只留 |stat| 最大的一个
ranks <- setNames(de$stat, de$gene_name)


# 步骤 2 · 取基因集 ------------------------------------------------------------
# spec 形如 "C2:CP" 或 "C3:TFT:GTRD"；msigdbr 10 起参数名改了，两种都兼容

get_sets <- function(spec) {
  p <- strsplit(spec, ":")[[1]]
  cat <- p[1]
  sub <- if (length(p) > 1) paste(p[-1], collapse = ":") else NULL
  if ("collection" %in% names(formals(msigdbr))) msigdbr(species = species, collection = cat, subcollection = sub)
  else msigdbr(species = species, category = cat, subcategory = sub)
}


# 步骤 3 · 逐个集合 ------------------------------------------------------------

summ <- list()
for (s in sets) {
  m <- get_sets(s)
  pw <- split(m$gene_symbol, m$gs_name)                # 通路名 → 基因列表

  set.seed(1)                                          # fgsea 有随机抽样
  r <- fgsea(pathways = pw, stats = ranks, minSize = 15, maxSize = 500)
  r <- r[order(r$padj), ]
  r$leadingEdge <- vapply(r$leadingEdge, paste, "", collapse = ";")    # 列表列转字符串才能写 CSV

  tag <- gsub("[:]", "_", s)                           # 冒号不能进文件名
  write.csv(as.data.frame(r), file.path(out, paste0("fgsea_", tag, ".csv")), row.names = FALSE)

  top <- head(r[r$padj < 0.25, ], 20)
  if (nrow(top) > 0) {
    # NES 柱图
    g <- ggplot(top, aes(reorder(pathway, NES), NES, fill = NES > 0)) +
      geom_col() +
      coord_flip() +
      labs(x = NULL, title = paste(s, "- top pathways, FDR < 0.25")) +
      theme_bw() +
      guides(fill = "none")
    ggsave(file.path(out, paste0("fgsea_", tag, "_top.pdf")), g, width = 9, height = 6)
    # 排第一通路的富集曲线
    pdf(file.path(out, paste0("fgsea_", tag, "_enrichment_top1.pdf")))
    print(plotEnrichment(pw[[top$pathway[1]]], ranks) + ggtitle(top$pathway[1]))
    dev.off()
  }
  summ[[s]] <- data.frame(collection = s, n_sets = length(pw), n_FDR_0.25 = sum(r$padj < 0.25, na.rm = TRUE))
}
print(do.call(rbind, summ))                            # 每个集合测了多少、显著多少
