#!/usr/bin/env Rscript
# Gene-expression vs overall survival in a non-TCGA cohort: Schatz/Dave-lab DLBCL (Reddy et al. Cell 2017; 1001 patients in the
# clinical panel, 775 with BAMs), genes TFRC and GAK, all patients and each Genomic.Risk.Model group -> 8 KM plots (2019).
# ORIGINAL now recovered: original_recovered/10_email_forwards_2022-01/a_code_by_ZG/Schatz_DLBCL_survival_analysis6.R.
# What this rewrite keeps from the original (verbatim logic):
#   featureCounts -s 1 -p -g gene_id on hg19 genes.gtf -> merge per-sample tables -> DESeq2 design ~1, estimateSizeFactors,
#   normalized counts; event = 1 - Censored; time = Overall.Survival.years; High/Low by MEDIAN (>= median = High);
#   p-value = Cox score (log-rank) test, summary(coxph(Surv ~ group))$sctest; plots per risk group.
# Changes vs original: function arguments instead of hard-coded /data/ZG paths; survminer plots; a summary table; optional
#   quartile split (reviewer suggestion 2019) kept as an option, default = median as in the original.
# Usage: Rscript 02_... <count_dir with *.count featureCounts tables> <clinical.tsv> <genes comma> <out_dir> [split=median|quartile]
#   clinical.tsv columns: ID, Overall.Survival.years, Censored (1 = censored), Genomic.Risk.Model; count file names contain _<ID>.
suppressPackageStartupMessages({library(survival); library(survminer); library(DESeq2)})
a <- commandArgs(TRUE); cdir <- a[1]; genes <- strsplit(a[3], ",")[[1]]; out <- a[4]
split <- if (length(a) >= 5) a[5] else "median"; dir.create(out, showWarnings = FALSE, recursive = TRUE)
enc <- if (length(a) >= 6) a[6] else ""                     # original panel file was UTF-16: pass "UTF-16"
cl <- read.table(a[2], header = TRUE, sep = "\t", fill = TRUE, check.names = TRUE, fileEncoding = enc)
names(cl)[names(cl) %in% c("Sample..ID", "Sample.ID")] <- "ID"
cl$event <- 1 - cl$Censored; cl$time <- as.numeric(cl$Overall.Survival.years); cl$ID <- as.integer(cl$ID)
fs <- list.files(cdir, pattern = "\\.count$", full.names = TRUE)
tabs <- lapply(fs, function(f) { x <- read.table(f, header = TRUE, check.names = FALSE, comment.char = "#"); setNames(x[, 7], x[, 1]) })
cnt <- do.call(cbind, tabs)
ids <- as.integer(sapply(strsplit(sub("\\..*$", "", basename(fs)), "_"), `[`, 2))   # as original: cut at first ".", 2nd "_" field
stopifnot(!anyNA(ids), !anyDuplicated(ids)); colnames(cnt) <- ids
dds <- estimateSizeFactors(DESeqDataSetFromMatrix(cnt, data.frame(row.names = colnames(cnt), ID = ids), ~ 1))
nc <- counts(dds, normalized = TRUE)
cl <- cl[cl$ID %in% ids & !is.na(cl$time) & !is.na(cl$event), ]
message("patients with counts and survival: ", nrow(cl))
rows <- list()
for (g in genes) for (pop in c("All", sort(unique(na.omit(cl$Genomic.Risk.Model))))) {
  d <- if (pop == "All") cl else cl[cl$Genomic.Risk.Model %in% pop, ]
  d$expr <- as.numeric(nc[g, as.character(d$ID)])
  d$grp <- if (split == "median") ifelse(d$expr >= median(d$expr), "High", "Low") else {
    q <- quantile(d$expr, c(.25, .75)); ifelse(d$expr >= q[2], "High", ifelse(d$expr <= q[1], "Low", NA)) }
  d <- d[!is.na(d$grp), ]; d$grp <- factor(d$grp, c("Low", "High"))
  cx <- summary(coxph(Surv(time, event) ~ grp, data = d))
  rows[[length(rows) + 1]] <- data.frame(gene = g, population = pop, n = nrow(d), events = sum(d$event),
    HR_High_vs_Low = cx$conf.int[1, 1], lo = cx$conf.int[1, 3], hi = cx$conf.int[1, 4], score_logrank_p = unname(cx$sctest["pvalue"]))
  fit <- survfit(Surv(time, event) ~ grp, data = d)
  pl <- ggsurvplot(fit, data = d, pval = TRUE, censor = TRUE, risk.table = TRUE, xlab = "Years", title = paste(g, "-", pop),
                   legend.labs = c("Low", "High"), palette = c("black", "red"))
  pdf(file.path(out, paste0(g, "_for_overall_survival_", gsub("[^A-Za-z0-9]", "_", pop), ".pdf")), 8, 8, onefile = FALSE); print(pl); dev.off()
}
res <- do.call(rbind, rows); write.csv(res, file.path(out, "expression_survival_summary.csv"), row.names = FALSE); print(res)
# 2019 result reported in the e-mail: GAK in the low-risk group p = 0.027; the other comparisons not significant.
# Original also fitted Surv ~ Highlow + strata(risk) with anova() against Surv ~ strata, for the risk-adjusted effect.
