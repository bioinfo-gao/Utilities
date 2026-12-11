#!/usr/bin/env Rscript
# Gene-expression vs overall survival in a non-TCGA cohort: Schatz lab DLBCL (EGA EGAD00001003600; 775 cases requested,
# 753 analysable after removing duplicates/missing clinical data, per user), genes TFRC and GAK, all patients and each
# clinical risk group (low / intermediate / high) -> 2 genes x 4 populations = 8 KM plots (2019-10/11).
# Original code lived in /data/ZG/RNA-seq/Schatz-code (not preserved) -> reconstruction.
# Usage: Rscript 02_... <expr.csv: rows genes, cols sample IDs> <clinical.csv: sample,os_time,os_status,risk> <genes comma> <out_dir> [split=quartile|median]
suppressPackageStartupMessages({library(survival); library(survminer)})
a <- commandArgs(TRUE); ex <- read.csv(a[1], row.names = 1, check.names = FALSE); cl <- read.csv(a[2], stringsAsFactors = FALSE)
genes <- strsplit(a[3], ",")[[1]]; out <- a[4]; split <- ifelse(length(a) >= 5, a[5], "quartile"); dir.create(out, showWarnings = FALSE)
cl <- cl[!duplicated(cl$sample) & !is.na(cl$os_time) & !is.na(cl$os_status) & cl$sample %in% colnames(ex), ]
message("analysable patients: ", nrow(cl))
rows <- list()
for (g in genes) for (pop in c("All", sort(unique(na.omit(cl$risk))))) {
  d <- if (pop == "All") cl else cl[cl$risk %in% pop, ]
  d$expr <- as.numeric(ex[g, d$sample]); q <- quantile(d$expr, c(.25, .5, .75))
  d$grp <- if (split == "median") ifelse(d$expr >= q[2], "High", "Low") else ifelse(d$expr >= q[3], "High", ifelse(d$expr <= q[1], "Low", NA))
  d <- d[!is.na(d$grp), ]; d$grp <- factor(d$grp, c("Low", "High"))
  fit <- survfit(Surv(os_time, os_status) ~ grp, data = d); p <- surv_pvalue(fit, data = d)$pval
  hr <- summary(coxph(Surv(os_time, os_status) ~ expr, data = d))$conf.int[1, c(1, 3, 4)]      # continuous expression
  rows[[length(rows) + 1]] <- data.frame(gene = g, population = pop, n = nrow(d), logrank_p = p, HR_per_unit = hr[1], lo = hr[2], hi = hr[3])
  pl <- ggsurvplot(fit, data = d, pval = TRUE, censor = TRUE, risk.table = TRUE, title = paste(g, "-", pop), legend.labs = c("Low", "High"))
  pdf(file.path(out, paste0("KM_", g, "_", pop, ".pdf")), width = 7, height = 7, onefile = FALSE); print(pl); dev.off()
}
res <- do.call(rbind, rows); write.csv(res, file.path(out, "expression_survival_summary.csv"), row.names = FALSE); print(res)
# 2019 result reported in the e-mail: GAK in the low-risk group p = 0.027; the other comparisons not significant.
