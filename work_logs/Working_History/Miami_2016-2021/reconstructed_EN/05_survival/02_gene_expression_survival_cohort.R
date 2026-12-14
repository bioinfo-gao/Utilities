#!/usr/bin/env Rscript
# =============================================================================
# 05_survival / 02  --  non-TCGA cohort: gene expression level and overall survival
# =============================================================================
#
# [Goal]
#   TFRC and GAK expression versus overall survival in a DLBCL (diffuse large B-cell lymphoma) cohort:
#   one KM plot for all patients and one per genomic risk group (8 plots in total, 2019).
#   Cohort: Schatz/Dave labs, Reddy et al. Cell 2017 (1001 in the clinical table, 775 with BAM).
#
# [Position in the workflow]
#   BAM → featureCounts -s 1 -p -g gene_id (hg19 genes.gtf) → *.count → [02 this script]
#
# [Input] positional arguments
#   $1  directory of count files (*.count, file name contains _<ID>)
#   $2  clinical.tsv   ID, Overall.Survival.years, Censored(1=censored), Genomic.Risk.Model
#   $3  gene names, comma-separated
#   $4  output directory
#   $5  optional split = median (default) | quartile
#   $6  optional clinical table encoding (pass "UTF-16" if the original file is UTF-16)
#
# [Output]  <gene>_for_overall_survival_<population>.pdf, expression_survival_summary.csv
#
# [Steps]
#   Step 1  read clinical table
#   Step 2  merge counts, normalize
#   Step 3  for each gene x population: group → Cox → KM
#
# [Statistical definitions]  (same as the original code)
#   event = 1 - Censored; expression >= median is High;
#   p value = Cox score test (= log-rank), i.e. summary(coxph)$sctest
#
# [Differences from the original code]  hard-coded paths became arguments; survminer plots; summary table added;
#   quartile grouping added as an option (2019 review suggestion); median remains the default.
#   The original also fitted Surv ~ Highlow + strata(risk) and compared it with a strata-only model by anova.
#
# [Results in 2019]  GAK p = 0.027 in the low-risk group; other comparisons not significant.
#
# [Usage]  Rscript 02_gene_expression_survival_cohort.R count_dir clinical.tsv TFRC,GAK out
#
# [Source] original recovered: original_recovered/10_email_forwards_2022-01/a_code_by_ZG/Schatz_DLBCL_survival_analysis6.R
# =============================================================================


suppressPackageStartupMessages({
  library(survival)
  library(survminer)
  library(DESeq2)      # Size-factor normalization only
})


# Step 1 · Arguments and clinical table ----------------------------------------

a <- commandArgs(TRUE)
cdir <- a[1]
genes <- strsplit(a[3], ",")[[1]]
out <- a[4]
split <- if (length(a) >= 5) a[5] else "median"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
enc <- if (length(a) >= 6) a[6] else ""                     # The original clinical table is UTF-16

cl <- read.table(a[2], header = TRUE, sep = "\t", fill = TRUE, check.names = TRUE, fileEncoding = enc)
names(cl)[names(cl) %in% c("Sample..ID", "Sample.ID")] <- "ID"
cl$event <- 1 - cl$Censored                                 # 1 = death
cl$time <- as.numeric(cl$Overall.Survival.years)
cl$ID <- as.integer(cl$ID)


# Step 2 · Expression matrix ---------------------------------------------------

fs <- list.files(cdir, pattern = "\\.count$", full.names = TRUE)
tabs <- lapply(fs, function(f) {
  x <- read.table(f, header = TRUE, check.names = FALSE, comment.char = "#")
  setNames(x[, 7], x[, 1])                                  # Counts in column 7, gene names in column 1
})
cnt <- do.call(cbind, tabs)
# Patient ID: cut the file name at the first ".", take the 2nd "_"-separated field (as in the original code)
ids <- as.integer(sapply(strsplit(sub("\\..*$", "", basename(fs)), "_"), `[`, 2))
stopifnot(!anyNA(ids), !anyDuplicated(ids))
colnames(cnt) <- ids

dds <- estimateSizeFactors(DESeqDataSetFromMatrix(cnt, data.frame(row.names = colnames(cnt), ID = ids), ~ 1))
nc <- counts(dds, normalized = TRUE)
cl <- cl[cl$ID %in% ids & !is.na(cl$time) & !is.na(cl$event), ]
message("patients with counts and survival: ", nrow(cl))


# Step 3 · For each gene x population ------------------------------------------
# Populations = all, plus each Genomic.Risk.Model level

rows <- list()
for (g in genes) for (pop in c("All", sort(unique(na.omit(cl$Genomic.Risk.Model))))) {
  d <- if (pop == "All") cl else cl[cl$Genomic.Risk.Model %in% pop, ]
  d$expr <- as.numeric(nc[g, as.character(d$ID)])

  # The grouping cutoff is computed within the current population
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
