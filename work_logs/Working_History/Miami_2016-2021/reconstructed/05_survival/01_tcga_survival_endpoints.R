#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 01  --  TCGA 四种生存终点 x 表达/评分分组
# =============================================================================
#
# 【目标】
#   某个评分（如间质评分）高低两组的生存是否不同，四个终点一起看：
#     OS  总生存          DSS 疾病特异生存
#     DFI 无病间期        PFI 无进展间期
#
# 【在流程中的位置】
#   评分表（xCell 评分或某基因表达） + TCGA-CDR 临床表 → 【01 本脚本】
#
# 【输入】 位置参数
#   $1  TCGA-CDR.csv   bcr_patient_barcode, type, OS, OS.time, DSS, DSS.time, DFI, DFI.time, PFI, PFI.time
#   $2  scores.csv     sample（TCGA barcode）, value
#   $3  输出目录
#   $4  可选 split = quartile（默认，前 25% vs 后 25%）| median
#   $5  可选 队列，如 PAAD
#
# 【输出】  KM_<终点>.pdf（Kaplan-Meier 曲线），survival_summary.csv（HR、CI、log-rank p）
#
# 【步骤】
#   步骤 1  读临床与评分，只留原发瘤，一患者一行
#   步骤 2  分组
#   步骤 3  逐终点：KM 曲线、log-rank、Cox
#
# 【依据】  A. Dosch 的 TCGA-PAAD 间质项目（2020-08 至 2021-05，邮件 17e2daf930fb1c28）：
#   177/185 个原发瘤有间质评分，按 xCell stroma score 取前后 25%。
#   终点数据源按 Lily Wang 建议用 TCGA Pan-Cancer CDR (Liu et al. Cell 2018, PMID 29625055)。
#   DLBCL 审稿意见（2019）：用四分位、纳入全部患者、log-rank p、标出删失点。
#
# 【临床数据下载】  clin <- TCGAbiolinks::GDCquery_clinic("TCGA-PAAD", "clinical")
#
# 【用法】  Rscript 01_tcga_survival_endpoints.R TCGA-CDR.csv scores.csv out quartile PAAD
# =============================================================================


suppressPackageStartupMessages({
  library(survival)    # Surv / survfit / coxph
  library(survminer)   # KM 作图
  library(dplyr)
})


# 步骤 1 · 读入与匹配 ----------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[3]
split <- ifelse(length(a) >= 4, a[4], "quartile")
coh <- ifelse(length(a) >= 5, a[5], NA)
dir.create(out, showWarnings = FALSE, recursive = TRUE)

cdr <- read.csv(a[1], stringsAsFactors = FALSE)
if (!is.na(coh)) cdr <- filter(cdr, type == coh)

sc <- read.csv(a[2], stringsAsFactors = FALSE) %>%
  filter(substr(sample, 14, 15) == "01") %>%                      # barcode 第 14-15 位 01 = 原发瘤（11 正常、06 转移被排除）
  mutate(bcr_patient_barcode = substr(sample, 1, 12)) %>%         # 前 12 位 = 患者
  distinct(bcr_patient_barcode, .keep_all = TRUE)

d <- inner_join(cdr, sc, by = "bcr_patient_barcode")
message("patients with endpoint data and a score: ", nrow(d))


# 步骤 2 · 分组 ----------------------------------------------------------------
# quartile 模式下中间 50% 记 NA（不参与比较）

q <- quantile(d$value, c(0.25, 0.5, 0.75), na.rm = TRUE)
d$group <- if (split == "median") ifelse(d$value >= q[2], "High", "Low") else
  ifelse(d$value >= q[3], "High", ifelse(d$value <= q[1], "Low", NA))


# 步骤 3 · 逐终点 --------------------------------------------------------------

res <- list()
for (ep in c("OS", "DSS", "DFI", "PFI")) {
  # 时间天 → 月；Low 作参照组
  dd <- d %>% transmute(time = .data[[paste0(ep, ".time")]] / 30.44, status = .data[[ep]], group = factor(group, c("Low", "High"))) %>%
    filter(!is.na(time), !is.na(status), !is.na(group))
  if (nrow(dd) < 10 || length(unique(dd$group)) < 2) next        # 样本太少或只剩一组则跳过

  fit <- survfit(Surv(time, status) ~ group, data = dd)          # KM
  lr <- survdiff(Surv(time, status) ~ group, data = dd)          # log-rank
  p <- 1 - pchisq(lr$chisq, 1)
  cx <- summary(coxph(Surv(time, status) ~ group, data = dd))    # HR = High 相对 Low
  res[[ep]] <- data.frame(endpoint = ep, n = nrow(dd), events = sum(dd$status), HR_High_vs_Low = cx$conf.int[1, 1],
                          lower95 = cx$conf.int[1, 3], upper95 = cx$conf.int[1, 4], logrank_p = p)

  g <- ggsurvplot(fit, data = dd, pval = TRUE, censor = TRUE, risk.table = TRUE, xlab = "Months", title = ep,
                  legend.labs = c("Low", "High"), palette = c("#377EB8", "#E41A1C"))
  pdf(file.path(out, paste0("KM_", ep, ".pdf")), width = 7, height = 7, onefile = FALSE)
  print(g)
  dev.off()
}

tab <- do.call(rbind, res)
write.csv(tab, file.path(out, "survival_summary.csv"), row.names = FALSE)
print(tab)
