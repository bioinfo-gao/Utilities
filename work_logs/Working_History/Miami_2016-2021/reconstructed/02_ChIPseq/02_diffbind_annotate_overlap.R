#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 02  --  差异结合 (DiffBind) + 峰注释 + 与差异表达基因取交集
# =============================================================================
#
# 【目标】  Briegel 实验室 LBH 项目（2020）：哪些基因既有结合变化又有表达变化
#
# 【在流程中的位置】
#   01（BAM + peaks） → 【02 本脚本】（每种组蛋白标记跑一次）
#
# 【输入】 位置参数
#   $1  DiffBind 样本表 csv
#   $2  对比因子列名，如 Condition
#   $3  RNA 差异表 csv（gene_name, padj, log2FoldChange）
#   $4  输出目录
#
# 【输出】
#   differential_peaks_annotated.csv   峰 + 基因组注释
#   peak_annotation_pie.pdf
#   RNAseq_DE_and_peak_genes.csv       交集基因
#
# 【步骤】
#   步骤 1  读样本表、在峰集上计数
#   步骤 2  差异分析（有重复 / 无重复两条路）
#   步骤 3  峰注释
#   步骤 4  与 RNA-seq DE 基因取交集
#
# 【重要口径】  某组没有生物学重复时，只报告 log2FC，不给 p 值（2020 Methods 原文）。
#
# 【与当年的差别】  当时用 DiffBind 1.20 + goldmine 1.0；goldmine 已从 Bioconductor
#   下架，这里用 ChIPseeker 代替，DiffBind 用现行接口。
#
# 【用法】
#   Rscript 02_diffbind_annotate_overlap.R samplesheet.csv Condition rna_DE.csv out
#   每个标记跑完后，再把各自的基因清单取交集画 Venn（VennDiagram 等）
#
# 【来源】 Methods 邮件；交付物：6 个 DE x H3K27Ac x H3K27me3 交集 CSV（2020-10-04）、
#          9 张 Venn（2020-10-13）
# =============================================================================


suppressPackageStartupMessages({
  library(DiffBind)                            # 差异结合
  library(ChIPseeker)                          # 峰注释
  library(TxDb.Hsapiens.UCSC.hg38.knownGene)   # hg38 基因模型
  library(org.Hs.eg.db)                        # Entrez → gene symbol
})


# 步骤 1 · 读入与计数 ----------------------------------------------------------

a <- commandArgs(TRUE)
ss <- a[1]
fac <- a[2]
rna <- read.csv(a[3])
out <- a[4]
dir.create(out, showWarnings = FALSE)

db <- dba(sampleSheet = ss)
db <- dba.count(db, summits = 250)             # 以峰顶为中心 ±250 bp 计数


# 步骤 2 · 差异分析 ------------------------------------------------------------

reps <- min(table(dba.show(db)[[fac]]))        # 最小组的重复数
if (reps >= 2) {
  db <- dba.normalize(db)
  db <- dba.contrast(db, categories = get(paste0("DBA_", toupper(fac))), minMembers = 2)
  db <- dba.analyze(db)
  rep <- dba.report(db, th = 0.05)
} else {
  # 无重复：只算两组均值的 log2 比值
  cnt <- dba.peakset(db, bRetrieve = TRUE)
  m <- as.data.frame(mcols(cnt))
  g <- dba.show(db)[[fac]]
  lv <- unique(g)                              # 第一个出现的水平作分母
  rep <- cnt
  mcols(rep) <- NULL
  rep$log2FC <- log2((rowMeans(m[, g == lv[2], drop = FALSE]) + 1) / (rowMeans(m[, g == lv[1], drop = FALSE]) + 1))
  message("no replicates -> log2FC only (", lv[2], " / ", lv[1], ")")
}


# 步骤 3 · 峰注释 --------------------------------------------------------------

anno <- annotatePeak(rep, TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene, tssRegion = c(-1000, 0), annoDb = "org.Hs.eg.db")   # 启动子 = TSS 上游 1 kb
ad <- as.data.frame(anno)
write.csv(ad, file.path(out, "differential_peaks_annotated.csv"), row.names = FALSE)
pdf(file.path(out, "peak_annotation_pie.pdf"))
plotAnnoPie(anno)
dev.off()


# 步骤 4 · 与 RNA-seq 取交集 ---------------------------------------------------

de <- unique(rna$gene_name[!is.na(rna$padj) & rna$padj < 0.05])
ov <- intersect(de, unique(ad$SYMBOL))
write.csv(data.frame(gene = ov), file.path(out, "RNAseq_DE_and_peak_genes.csv"), row.names = FALSE)
message("DE genes: ", length(de), "; genes with differential peak: ", length(unique(ad$SYMBOL)), "; overlap: ", length(ov))
