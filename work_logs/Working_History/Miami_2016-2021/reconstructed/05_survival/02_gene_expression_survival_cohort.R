#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 02  --  非 TCGA 队列：基因表达高低与总生存
# =============================================================================
#
# 【目标】
#   DLBCL（弥漫大 B 细胞淋巴瘤）队列中 TFRC、GAK 表达与总生存的关系，
#   全体患者及每个基因组风险组各一张 KM 图（共 8 张，2019）。
#   队列：Schatz/Dave 实验室，Reddy et al. Cell 2017（临床表 1001 人，有 BAM 的 775 人）。
#
# 【在流程中的位置】
#   BAM → featureCounts -s 1 -p -g gene_id（hg19 genes.gtf） → *.count → 【02 本脚本】
#
# 【输入】 位置参数
#   $1  count 文件目录（*.count，文件名含 _<ID>）
#   $2  clinical.tsv   ID, Overall.Survival.years, Censored(1=删失), Genomic.Risk.Model
#   $3  基因名，逗号分隔
#   $4  输出目录
#   $5  可选 split = median（默认）| quartile
#   $6  可选 临床表编码（原文件是 UTF-16 时传 "UTF-16"）
#
# 【输出】  <基因>_for_overall_survival_<人群>.pdf，expression_survival_summary.csv
#
# 【步骤】
#   步骤 1  读临床表
#   步骤 2  合并计数、归一化
#   步骤 3  逐 基因 x 人群：分组 → Cox → KM
#
# 【统计口径】（与原代码一致）
#   event = 1 - Censored；表达 >= 中位数记 High；
#   p 值 = Cox score 检验 (= log-rank)，即 summary(coxph)$sctest
#
# 【与原代码的差别】  硬编码路径改为参数；survminer 作图；新增汇总表；
#   四分位分组作为可选项（2019 审稿建议），默认仍用中位数。
#   原代码还拟合了 Surv ~ Highlow + strata(risk) 并与仅分层模型做 anova。
#
# 【2019 当时结果】  GAK 在低风险组 p = 0.027，其余比较不显著。
#
# 【用法】  Rscript 02_gene_expression_survival_cohort.R count_dir clinical.tsv TFRC,GAK out
#
# 【来源】 原件已找回：original_recovered/10_email_forwards_2022-01/a_code_by_ZG/Schatz_DLBCL_survival_analysis6.R
# =============================================================================


suppressPackageStartupMessages({
  library(survival)
  library(survminer)
  library(DESeq2)      # 只用 size factor 归一化
})


# 步骤 1 · 参数与临床表 --------------------------------------------------------

a <- commandArgs(TRUE)
cdir <- a[1]
genes <- strsplit(a[3], ",")[[1]]
out <- a[4]
split <- if (length(a) >= 5) a[5] else "median"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
enc <- if (length(a) >= 6) a[6] else ""                     # 原临床表是 UTF-16

cl <- read.table(a[2], header = TRUE, sep = "\t", fill = TRUE, check.names = TRUE, fileEncoding = enc)
names(cl)[names(cl) %in% c("Sample..ID", "Sample.ID")] <- "ID"
cl$event <- 1 - cl$Censored                                 # 1 = 死亡
cl$time <- as.numeric(cl$Overall.Survival.years)
cl$ID <- as.integer(cl$ID)


# 步骤 2 · 表达矩阵 ------------------------------------------------------------

fs <- list.files(cdir, pattern = "\\.count$", full.names = TRUE)
tabs <- lapply(fs, function(f) {
  x <- read.table(f, header = TRUE, check.names = FALSE, comment.char = "#")
  setNames(x[, 7], x[, 1])                                  # 第 7 列计数，第 1 列基因名
})
cnt <- do.call(cbind, tabs)
# 患者 ID：文件名在第一个 "." 处截断后，取 "_" 分隔的第 2 段（原代码做法）
ids <- as.integer(sapply(strsplit(sub("\\..*$", "", basename(fs)), "_"), `[`, 2))
stopifnot(!anyNA(ids), !anyDuplicated(ids))
colnames(cnt) <- ids

dds <- estimateSizeFactors(DESeqDataSetFromMatrix(cnt, data.frame(row.names = colnames(cnt), ID = ids), ~ 1))
nc <- counts(dds, normalized = TRUE)
cl <- cl[cl$ID %in% ids & !is.na(cl$time) & !is.na(cl$event), ]
message("patients with counts and survival: ", nrow(cl))


# 步骤 3 · 逐 基因 x 人群 ------------------------------------------------------
# 人群 = 全体，以及每个 Genomic.Risk.Model 水平

rows <- list()
for (g in genes) for (pop in c("All", sort(unique(na.omit(cl$Genomic.Risk.Model))))) {
  d <- if (pop == "All") cl else cl[cl$Genomic.Risk.Model %in% pop, ]
  d$expr <- as.numeric(nc[g, as.character(d$ID)])

  # 分组阈值在当前人群内计算
  d$grp <- if (split == "median") ifelse(d$expr >= median(d$expr), "High", "Low") else {
    q <- quantile(d$expr, c(.25, .75))
    ifelse(d$expr >= q[2], "High", ifelse(d$expr <= q[1], "Low", NA))
  }
  d <- d[!is.na(d$grp), ]
  d$grp <- factor(d$grp, c("Low", "High"))

  cx <- summary(coxph(Surv(time, event) ~ grp, data = d))
  rows[[length(rows) + 1]] <- data.frame(gene = g, population = pop, n = nrow(d), events = sum(d$event),
    HR_High_vs_Low = cx$conf.int[1, 1], lo = cx$conf.int[1, 3], hi = cx$conf.int[1, 4], score_logrank_p = unname(cx$sctest["pvalue"]))

  fit <- survfit(Surv(time, event) ~ grp, data = d)
  pl <- ggsurvplot(fit, data = d, pval = TRUE, censor = TRUE, risk.table = TRUE, xlab = "Years", title = paste(g, "-", pop),
                   legend.labs = c("Low", "High"), palette = c("black", "red"))
  pdf(file.path(out, paste0(g, "_for_overall_survival_", gsub("[^A-Za-z0-9]", "_", pop), ".pdf")), 8, 8, onefile = FALSE)
  print(pl)
  dev.off()
}
res <- do.call(rbind, rows)
write.csv(res, file.path(out, "expression_survival_summary.csv"), row.names = FALSE)
print(res)
