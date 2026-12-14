#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 01  --  TCGA, four survival endpoints x expression / score groups
# =============================================================================
#
# [Goal]
#   Does survival differ between high and low groups of a score (e.g. stroma score); all four endpoints together:
#     OS  overall survival        DSS disease-specific survival
#     DFI disease-free interval   PFI progression-free interval
#
# [Position in the workflow]
#   Score table (xCell score or expression of a gene) + TCGA-CDR clinical table → [01 this script]
#
# [Input] positional arguments
#   $1  TCGA-CDR.csv   bcr_patient_barcode, type, OS, OS.time, DSS, DSS.time, DFI, DFI.time, PFI, PFI.time
#   $2  scores.csv     sample (TCGA barcode), value
#   $3  output directory
#   $4  optional split = quartile (default, top 25% vs bottom 25%) | median
#   $5  optional cohort, e.g. PAAD
#
# [Output]  KM_<endpoint>.pdf (Kaplan-Meier curves), survival_summary.csv (HR, CI, log-rank p)
#
# [Steps]
#   Step 1  read clinical data and scores; primary tumors only, one row per patient
#   Step 2  grouping
#   Step 3  per endpoint: KM curve, log-rank, Cox
#
# [Basis]  A. Dosch's TCGA-PAAD stroma project (2020-08 to 2021-05, email 17e2daf930fb1c28):
#   177/185 primary tumors had a stroma score; top and bottom 25% by xCell stroma score.
#   Endpoint source: TCGA Pan-Cancer CDR, as suggested by Lily Wang (Liu et al. Cell 2018, PMID 29625055).
#   DLBCL review comments (2019): use quartiles, include all patients, log-rank p, mark censoring.
#
# [Clinical data download]  clin <- TCGAbiolinks::GDCquery_clinic("TCGA-PAAD", "clinical")
#
# [Usage]  Rscript 01_tcga_survival_endpoints.R TCGA-CDR.csv scores.csv out quartile PAAD
# =============================================================================


suppressPackageStartupMessages({
  library(survival)    # Surv / survfit / coxph
  library(survminer)   # KM plotting
  library(dplyr)
})


# Step 1 · Read and match ------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[3]
split <- ifelse(length(a) >= 4, a[4], "quartile")
coh <- ifelse(length(a) >= 5, a[5], NA)
dir.create(out, showWarnings = FALSE, recursive = TRUE)

cdr <- read.csv(a[1], stringsAsFactors = FALSE)
if (!is.na(coh)) cdr <- filter(cdr, type == coh)

sc <- read.csv(a[2], stringsAsFactors = FALSE) %>%
  filter(substr(sample, 14, 15) == "01") %>%                      # Barcode positions 14-15: 01 = primary tumor (11 normal and 06 metastasis excluded)
  mutate(bcr_patient_barcode = substr(sample, 1, 12)) %>%         # First 12 characters = patient
  distinct(bcr_patient_barcode, .keep_all = TRUE)

d <- inner_join(cdr, sc, by = "bcr_patient_barcode")
message("patients with endpoint data and a score: ", nrow(d))


# Step 2 · Grouping ------------------------------------------------------------
# In quartile mode the middle 50% is NA (not compared)

q <- quantile(d$value, c(0.25, 0.5, 0.75), na.rm = TRUE)
d$group <- if (split == "median") ifelse(d$value >= q[2], "High", "Low") else
  ifelse(d$value >= q[3], "High", ifelse(d$value <= q[1], "Low", NA))


# Step 3 · Per endpoint --------------------------------------------------------

res <- list()
for (ep in c("OS", "DSS", "DFI", "PFI")) {
  # Time in days → months; Low is the reference group
  dd <- d %>% transmute(time = .data[[paste0(ep, ".time")]] / 30.44, status = .data[[ep]], group = factor(group, c("Low", "High"))) %>%
    filter(!is.na(time), !is.na(status), !is.na(group))
  if (nrow(dd) < 10 || length(unique(dd$group)) < 2) next        # Skip if too few samples or only one group left

  fit <- survfit(Surv(time, status) ~ group, data = dd)          # KM
  lr <- survdiff(Surv(time, status) ~ group, data = dd)          # log-rank
  p <- 1 - pchisq(lr$chisq, 1)
  cx <- summary(coxph(Surv(time, status) ~ group, data = dd))    # HR = High relative to Low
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
