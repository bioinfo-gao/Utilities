#!/usr/bin/env Rscript
# =============================================================================
# 09_methylation_450K_TCGA / 01  --  胃癌复发相关 CpG：450K 探针过滤 + 线性模型
# =============================================================================
#
# 【目标】
#   TCGA-STAD（胃腺癌）II + III 期：复发高危与低危患者之间哪些 CpG 甲基化不同
#   （Zhen Gao / Lily Wang / Xi Chen, 2017-05-31）。
#
# 【在流程中的位置】
#   UCSC Xena 下载的 beta 矩阵 + 临床表（在本脚本外整理出 group/age/gender）
#   → 【01 本脚本】
#
# 【输入】 位置参数
#   $1  beta.tsv            探针 x 样本（Xena 格式，首列探针 ID）
#   $2  pheno.csv           sample, group(high|low), age, gender
#   $3  probe_chr.csv       probe, chr
#   $4  exclude_probes.txt  交叉反应探针 + SNP 探针，每行一个
#   $5  输出目录
#
# 【输出】
#   probe_filter_audit.csv             每步过滤后剩多少探针
#   CpG_M_group_age_gender_all.csv     全部 CpG 的模型结果
#   CpG_P0.05_absEstimate_gt1.csv      入选 CpG
#
# 【步骤】
#   步骤 1  读数据、对齐样本
#   步骤 2  5 类探针过滤（全 NA / chrX,Y / 交叉反应 / SNP / 几乎不变化）
#   步骤 3  beta → M 值
#   步骤 4  每个 CpG 拟合 M ~ group + age + gender
#   步骤 5  筛选并输出
#
# 【分组定义】  高危 = 2 年内复发；低危 = 随访满 2 年且未复发
# 【方向】      Estimate = 低危平均 M - 高危平均 M
# 【入选】      P < 0.05 且 |Estimate| > 1
#
# 【当年数目】  580 例临床 x 119 变量 → II+III 期 352 → 高危 56 / 低危 71；
#   甲基化 485,577 探针 x 399 样本 → 有表型的 50 高危 / 64 低危；
#   过滤后 266,201 CpG；P<0.05 共 17,754；|Estimate|>1 共 212
#
# 【说明】  用矩阵形式做逐 CpG 最小二乘（与逐个 lm() 结果相同，已核对）。
#   自定部分：beta 截断到 [0.001, 0.999] 再取 M；增加了 FDR 列（2017 摘要里没有）。
#
# 【用法】
#   Rscript 01_450k_probe_filter_and_linear_model.R beta.tsv pheno.csv probe_chr.csv exclude_probes.txt out
#
# 【来源】 "Summary for Gastric Cancer dataset_5-31-2017.docx" (original_recovered/10_*/c_*)；
#   探针清单来自 Chen et al. 2013 Epigenetics（Weksberg 实验室）
# =============================================================================


suppressPackageStartupMessages(library(data.table))


# 步骤 1 · 读数据 --------------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[5]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

b <- fread(a[1], data.table = FALSE)
rownames(b) <- b[[1]]
b <- as.matrix(b[, -1])

ph <- read.csv(a[2], stringsAsFactors = FALSE)
ph <- ph[ph$group %in% c("high", "low") & ph$sample %in% colnames(b), ]
ph <- ph[complete.cases(ph[, c("group", "age", "gender")]), ]     # 协变量缺失的样本去掉
b <- b[, ph$sample, drop = FALSE]                                 # 矩阵列顺序 = 表型行顺序
chr <- read.csv(a[3], stringsAsFactors = FALSE)
excl <- readLines(a[4])


# 步骤 2 · 探针过滤（带审计） --------------------------------------------------

audit <- data.frame(step = "start", probes = nrow(b))
# 应用一个过滤条件，并记录剩余探针数
step <- function(keep, lab) {
  b <<- b[keep, , drop = FALSE]
  audit <<- rbind(audit, data.frame(step = lab, probes = nrow(b)))
}
step(rowSums(!is.na(b)) > 0, "1_drop_all_NA")
step(!rownames(b) %in% chr$probe[chr$chr %in% c("X", "Y", "chrX", "chrY")], "2_drop_chrX_chrY")
step(!rownames(b) %in% excl, "3_4_drop_cross_reactive_and_SNP")
# 所有样本都 < 0.15 或都 > 0.85 = 几乎不变化
step(!(apply(b, 1, function(v) all(v < 0.15, na.rm = TRUE)) | apply(b, 1, function(v) all(v > 0.85, na.rm = TRUE))), "5_drop_non_varying")
print(audit)
write.csv(audit, file.path(out, "probe_filter_audit.csv"), row.names = FALSE)
message("samples: high = ", sum(ph$group == "high"), ", low = ", sum(ph$group == "low"))


# 步骤 3 · M 值 ----------------------------------------------------------------
# M = log2(beta / (1 - beta))，方差比 beta 稳定

bb <- pmin(pmax(b, 0.001), 0.999)
M <- log2(bb / (1 - bb))


# 步骤 4 · 逐 CpG 线性模型 -----------------------------------------------------

X <- model.matrix(~ factor(group, c("high", "low")) + age + gender, data = ph)    # high 为参照，第 2 个系数 = low - high
colnames(X)[2] <- "group_low_vs_high"

# 一次性对所有 CpG 做最小二乘。Y 的行 = CpG
ols <- function(Y, X) {
  XtXi <- solve(crossprod(X))
  B <- Y %*% X %*% XtXi                      # 系数
  R <- Y - B %*% t(X)                        # 残差
  df <- nrow(X) - ncol(X)
  s2 <- rowSums(R^2) / df
  se <- sqrt(s2 * XtXi[2, 2])
  t <- B[, 2] / se
  data.frame(Estimate = B[, 2], SE = se, t = t, P = 2 * pt(-abs(t), df))
}

# 无缺失的 CpG 走矩阵算法
cc <- rowSums(is.na(M)) == 0
res <- ols(M[cc, , drop = FALSE], X)

# 有缺失的 CpG 逐个 lm()，只用非缺失样本
if (any(!cc)) {
  r2 <- t(sapply(which(!cc), function(i) {
    ok <- !is.na(M[i, ])
    f <- summary(lm(M[i, ok] ~ X[ok, -1]))$coefficients
    if (nrow(f) < 2) c(NA, NA, NA, NA) else f[2, ]
  }))
  res <- rbind(res, setNames(data.frame(r2, row.names = rownames(M)[!cc]), names(res)))
}


# 步骤 5 · 输出 ----------------------------------------------------------------

res$FDR <- p.adjust(res$P, "BH")
res$probe <- rownames(res)
res <- res[order(res$P), c("probe", "Estimate", "SE", "t", "P", "FDR")]
fwrite(res, file.path(out, "CpG_M_group_age_gender_all.csv"))

sel <- res[res$P < 0.05 & abs(res$Estimate) > 1, ]        # 用名义 P（沿用 2017 口径），不是 FDR
fwrite(sel, file.path(out, "CpG_P0.05_absEstimate_gt1.csv"))
message(sprintf("tested %d CpGs; P < 0.05: %d; P < 0.05 & |Estimate| > 1: %d", nrow(res), sum(res$P < 0.05, na.rm = TRUE), nrow(sel)))
