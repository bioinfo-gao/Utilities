#!/usr/bin/env Rscript
# Survival by expression / score group with the four TCGA endpoints (OS, DSS, DFI, PFI).
# Evidence: TCGA-PAAD stroma project for A. Dosch (2020-08..2021-05, e-mail 17e2daf930fb1c28): 177/185 primary tumours
#   with a stroma score; groups by xCell stroma score top vs bottom 25%; "survival plots with multiple endpoints OS, DFI, DSS, PFI";
# endpoint source chosen with Lily Wang's advice (e-mail 17e2e1d6860a775e): TCGA Pan-Cancer Clinical Data Resource
#   (Liu et al. Cell 2018, PMID 29625055) columns OS/OS.time, DSS, DFI, PFI merged to GDC clinical by patient barcode;
# review by Chen/Ban (DLBCL 2019, e-mail 17e2e3e1d8977837): use top/bottom quartiles, all patients, log-rank p, censor marks.
# Usage: Rscript 01_... <TCGA-CDR.csv (bcr_patient_barcode,type,OS,OS.time,DSS,DSS.time,DFI,DFI.time,PFI,PFI.time)>
#                       <scores.csv: sample (TCGA barcode), value> <out_dir> [split=quartile|median] [cohort=PAAD]
suppressPackageStartupMessages({library(survival); library(survminer); library(dplyr)})
a <- commandArgs(TRUE); out <- a[3]; split <- ifelse(length(a) >= 4, a[4], "quartile"); coh <- ifelse(length(a) >= 5, a[5], NA)
dir.create(out, showWarnings = FALSE, recursive = TRUE)
cdr <- read.csv(a[1], stringsAsFactors = FALSE); if (!is.na(coh)) cdr <- filter(cdr, type == coh)
sc <- read.csv(a[2], stringsAsFactors = FALSE) %>%
  filter(substr(sample, 14, 15) == "01") %>%                      # primary tumour only (exclude normals 11, metastases 06)
  mutate(bcr_patient_barcode = substr(sample, 1, 12)) %>% distinct(bcr_patient_barcode, .keep_all = TRUE)
d <- inner_join(cdr, sc, by = "bcr_patient_barcode")
message("patients with endpoint data and a score: ", nrow(d))
q <- quantile(d$value, c(0.25, 0.5, 0.75), na.rm = TRUE)
d$group <- if (split == "median") ifelse(d$value >= q[2], "High", "Low") else
  ifelse(d$value >= q[3], "High", ifelse(d$value <= q[1], "Low", NA))
res <- list()
for (ep in c("OS", "DSS", "DFI", "PFI")) {
  dd <- d %>% transmute(time = .data[[paste0(ep, ".time")]] / 30.44, status = .data[[ep]], group = factor(group, c("Low", "High"))) %>%
    filter(!is.na(time), !is.na(status), !is.na(group))
  if (nrow(dd) < 10 || length(unique(dd$group)) < 2) next
  fit <- survfit(Surv(time, status) ~ group, data = dd)
  lr <- survdiff(Surv(time, status) ~ group, data = dd); p <- 1 - pchisq(lr$chisq, 1)
  cx <- summary(coxph(Surv(time, status) ~ group, data = dd))
  res[[ep]] <- data.frame(endpoint = ep, n = nrow(dd), events = sum(dd$status), HR_High_vs_Low = cx$conf.int[1, 1],
                          lower95 = cx$conf.int[1, 3], upper95 = cx$conf.int[1, 4], logrank_p = p)
  g <- ggsurvplot(fit, data = dd, pval = TRUE, censor = TRUE, risk.table = TRUE, xlab = "Months", title = ep,
                  legend.labs = c("Low", "High"), palette = c("#377EB8", "#E41A1C"))
  pdf(file.path(out, paste0("KM_", ep, ".pdf")), width = 7, height = 7, onefile = FALSE); print(g); dev.off()
}
tab <- do.call(rbind, res); write.csv(tab, file.path(out, "survival_summary.csv"), row.names = FALSE); print(tab)
# GDC clinical download used at the time (TCGAbiolinks):  clin <- TCGAbiolinks::GDCquery_clinic("TCGA-PAAD", "clinical")
