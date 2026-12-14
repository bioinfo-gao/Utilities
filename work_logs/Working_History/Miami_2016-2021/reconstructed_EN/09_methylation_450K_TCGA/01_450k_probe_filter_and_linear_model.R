#!/usr/bin/env Rscript
# =============================================================================
# 09_methylation_450K_TCGA / 01  --  recurrence-associated CpGs in gastric cancer: 450K probe filtering + linear model
# =============================================================================
#
# [Goal]
#   TCGA-STAD (stomach adenocarcinoma) stage II + III: which CpGs differ in methylation between high- and low-risk recurrence patients
#   (Zhen Gao / Lily Wang / Xi Chen, 2017-05-31).
#
# [Position in the workflow]
#   Beta matrix + clinical table from UCSC Xena (group/age/gender prepared outside this script)
#   → [01 this script]
#
# [Input] positional arguments
#   $1  beta.tsv            probe x sample (Xena format, first column probe ID)
#   $2  pheno.csv           sample, group(high|low), age, gender
#   $3  probe_chr.csv       probe, chr
#   $4  exclude_probes.txt  cross-reactive probes + SNP probes, one per line
#   $5  output directory
#
# [Output]
#   probe_filter_audit.csv             probes left after each filter
#   CpG_M_group_age_gender_all.csv     model results for all CpGs
#   CpG_P0.05_absEstimate_gt1.csv      selected CpGs
#
# [Steps]
#   Step 1  read data, align samples
#   Step 2  5 probe filters (all NA / chrX,Y / cross-reactive / SNP / nearly invariant)
#   Step 3  beta → M value
#   Step 4  fit M ~ group + age + gender for each CpG
#   Step 5  select and write
#
# [Group definition]  high risk = recurrence within 2 years; low risk = followed >= 2 years without recurrence
# [Direction]         Estimate = mean M of low risk - mean M of high risk
# [Selection]         P < 0.05 and |Estimate| > 1
#
# [Counts then]  580 clinical cases x 119 variables → stage II+III 352 → high risk 56 / low risk 71;
#   methylation 485,577 probes x 399 samples → 50 high risk / 64 low risk with phenotype;
#   266,201 CpGs after filtering; 17,754 with P<0.05; 212 with |Estimate|>1
#
# [Note]  Per-CpG least squares in matrix form (checked to give the same results as separate lm()).
#   My own choices: beta clipped to [0.001, 0.999] before M; FDR column added (not in the 2017 summary).
#
# [Usage]
#   Rscript 01_450k_probe_filter_and_linear_model.R beta.tsv pheno.csv probe_chr.csv exclude_probes.txt out
#
# [Source] "Summary for Gastric Cancer dataset_5-31-2017.docx" (original_recovered/10_*/c_*);
#   probe list from Chen et al. 2013 Epigenetics (Weksberg lab)
# =============================================================================


suppressPackageStartupMessages(library(data.table))


# Step 1 · Read data -----------------------------------------------------------

a <- commandArgs(TRUE)
out <- a[5]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

b <- fread(a[1], data.table = FALSE)
rownames(b) <- b[[1]]
b <- as.matrix(b[, -1])

ph <- read.csv(a[2], stringsAsFactors = FALSE)
ph <- ph[ph$group %in% c("high", "low") & ph$sample %in% colnames(b), ]
ph <- ph[complete.cases(ph[, c("group", "age", "gender")]), ]     # Drop samples with missing covariates
b <- b[, ph$sample, drop = FALSE]                                 # Matrix column order = phenotype row order
chr <- read.csv(a[3], stringsAsFactors = FALSE)
excl <- readLines(a[4])


# Step 2 · Probe filtering (with audit) ----------------------------------------

audit <- data.frame(step = "start", probes = nrow(b))
# Apply one filter and record the number of probes left
step <- function(keep, lab) {
  b <<- b[keep, , drop = FALSE]
  audit <<- rbind(audit, data.frame(step = lab, probes = nrow(b)))
}
step(rowSums(!is.na(b)) > 0, "1_drop_all_NA")
step(!rownames(b) %in% chr$probe[chr$chr %in% c("X", "Y", "chrX", "chrY")], "2_drop_chrX_chrY")
step(!rownames(b) %in% excl, "3_4_drop_cross_reactive_and_SNP")
# All samples < 0.15 or all > 0.85 = nearly invariant
step(!(apply(b, 1, function(v) all(v < 0.15, na.rm = TRUE)) | apply(b, 1, function(v) all(v > 0.85, na.rm = TRUE))), "5_drop_non_varying")
print(audit)
write.csv(audit, file.path(out, "probe_filter_audit.csv"), row.names = FALSE)
message("samples: high = ", sum(ph$group == "high"), ", low = ", sum(ph$group == "low"))


# Step 3 · M values ------------------------------------------------------------
# M = log2(beta / (1 - beta)); variance more stable than beta

bb <- pmin(pmax(b, 0.001), 0.999)
M <- log2(bb / (1 - bb))


# Step 4 · Per-CpG linear model ------------------------------------------------

X <- model.matrix(~ factor(group, c("high", "low")) + age + gender, data = ph)    # high is the reference; the 2nd coefficient = low - high
colnames(X)[2] <- "group_low_vs_high"

# Least squares for all CpGs at once. Rows of Y = CpGs
ols <- function(Y, X) {
  XtXi <- solve(crossprod(X))
  B <- Y %*% X %*% XtXi                      # Coefficients
  R <- Y - B %*% t(X)                        # Residuals
  df <- nrow(X) - ncol(X)
  s2 <- rowSums(R^2) / df
  se <- sqrt(s2 * XtXi[2, 2])
  t <- B[, 2] / se
  data.frame(Estimate = B[, 2], SE = se, t = t, P = 2 * pt(-abs(t), df))
}

# CpGs without missing values use the matrix algorithm
cc <- rowSums(is.na(M)) == 0
res <- ols(M[cc, , drop = FALSE], X)

# CpGs with missing values: one lm() each, non-missing samples only
if (any(!cc)) {
  r2 <- t(sapply(which(!cc), function(i) {
    ok <- !is.na(M[i, ])
    f <- summary(lm(M[i, ok] ~ X[ok, -1]))$coefficients
    if (nrow(f) < 2) c(NA, NA, NA, NA) else f[2, ]
  }))
  res <- rbind(res, setNames(data.frame(r2, row.names = rownames(M)[!cc]), names(res)))
}


# Step 5 · Output --------------------------------------------------------------

res$FDR <- p.adjust(res$P, "BH")
res$probe <- rownames(res)
res <- res[order(res$P), c("probe", "Estimate", "SE", "t", "P", "FDR")]
fwrite(res, file.path(out, "CpG_M_group_age_gender_all.csv"))

sel <- res[res$P < 0.05 & abs(res$Estimate) > 1, ]        # Nominal P (as in 2017), not FDR
fwrite(sel, file.path(out, "CpG_P0.05_absEstimate_gt1.csv"))
message(sprintf("tested %d CpGs; P < 0.05: %d; P < 0.05 & |Estimate| > 1: %d", nrow(res), sum(res$P < 0.05, na.rm = TRUE), nrow(sel)))
