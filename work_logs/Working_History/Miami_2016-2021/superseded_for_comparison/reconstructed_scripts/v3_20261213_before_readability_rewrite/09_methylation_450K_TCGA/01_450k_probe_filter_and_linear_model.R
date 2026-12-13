#!/usr/bin/env Rscript
# TCGA 450K methylation: recurrence-risk CpGs in gastric cancer (TCGA-STAD), Zhen Gao / Lily Wang / Xi Chen, 2017-05-31.
# Evidence: "Summary for Gastric Cancer dataset_5-31-2017.docx" (original_recovered/10_*/c_*), steps copied from it:
#   phenotype: UCSC Xena TCGA.STAD.sampleMap/STAD_clinicalMatrix (580 samples x 119 vars); stage II+III (352 patients);
#     high risk = recurrence before 2 years (56); low risk = no recurrence and followed >= 2 years (71)
#   methylation: Xena TCGA.STAD.sampleMap/HumanMethylation450 (485,577 probes x 399 samples) -> 50 high / 64 low with phenotype
#   filters: (1) probes NA in all samples, (2) chrX/chrY probes, (3) cross-reactive probes, (4) probes at SNPs (both lists from
#     Chen et al. 2013 Epigenetics, Weksberg lab), (5) non-varying probes: all beta < 0.15 or all beta > 0.85  -> 266,201 CpGs left
#   model per CpG: M value ~ group + age + gender ; 17,754 CpGs P < 0.05 ; |Estimate| > 1 -> 212 CpGs,
#     Estimate = mean M(low risk) - mean M(high risk)
# Reconstruction: per-CpG ordinary least squares done in matrix form (same estimates/p-values as lm() per CpG; checked);
# beta clamped to [0.001, 0.999] before M = log2(beta / (1 - beta)) -- the clamp is my choice; FDR column added (not in 2017 summary).
# Usage: Rscript 01_... <beta.tsv: probes x samples (Xena format, first column = probe)> <pheno.csv: sample,group(high|low),age,gender>
#        <probe_chr.csv: probe,chr> <exclude_probes.txt: cross-reactive + SNP probes, one per line> <out_dir>
suppressPackageStartupMessages(library(data.table))
a <- commandArgs(TRUE); out <- a[5]; dir.create(out, showWarnings = FALSE, recursive = TRUE)
b <- fread(a[1], data.table = FALSE); rownames(b) <- b[[1]]; b <- as.matrix(b[, -1])
ph <- read.csv(a[2], stringsAsFactors = FALSE); ph <- ph[ph$group %in% c("high", "low") & ph$sample %in% colnames(b), ]
ph <- ph[complete.cases(ph[, c("group", "age", "gender")]), ]
b <- b[, ph$sample, drop = FALSE]
chr <- read.csv(a[3], stringsAsFactors = FALSE); excl <- readLines(a[4])
audit <- data.frame(step = "start", probes = nrow(b))
step <- function(keep, lab) { b <<- b[keep, , drop = FALSE]; audit <<- rbind(audit, data.frame(step = lab, probes = nrow(b))) }
step(rowSums(!is.na(b)) > 0, "1_drop_all_NA")
step(!rownames(b) %in% chr$probe[chr$chr %in% c("X", "Y", "chrX", "chrY")], "2_drop_chrX_chrY")
step(!rownames(b) %in% excl, "3_4_drop_cross_reactive_and_SNP")
step(!(apply(b, 1, function(v) all(v < 0.15, na.rm = TRUE)) | apply(b, 1, function(v) all(v > 0.85, na.rm = TRUE))), "5_drop_non_varying")
print(audit); write.csv(audit, file.path(out, "probe_filter_audit.csv"), row.names = FALSE)
message("samples: high = ", sum(ph$group == "high"), ", low = ", sum(ph$group == "low"))
bb <- pmin(pmax(b, 0.001), 0.999); M <- log2(bb / (1 - bb))
X <- model.matrix(~ factor(group, c("high", "low")) + age + gender, data = ph)    # coef 2 = low - high
colnames(X)[2] <- "group_low_vs_high"
ols <- function(Y, X) {                                       # rows of Y = CpGs; complete rows only, rest done one by one
  XtXi <- solve(crossprod(X)); B <- Y %*% X %*% XtXi
  R <- Y - B %*% t(X); df <- nrow(X) - ncol(X); s2 <- rowSums(R^2) / df
  se <- sqrt(s2 * XtXi[2, 2]); t <- B[, 2] / se
  data.frame(Estimate = B[, 2], SE = se, t = t, P = 2 * pt(-abs(t), df))
}
cc <- rowSums(is.na(M)) == 0
res <- ols(M[cc, , drop = FALSE], X)
if (any(!cc)) {
  r2 <- t(sapply(which(!cc), function(i) { ok <- !is.na(M[i, ]); f <- summary(lm(M[i, ok] ~ X[ok, -1]))$coefficients
    if (nrow(f) < 2) c(NA, NA, NA, NA) else f[2, ] }))
  res <- rbind(res, setNames(data.frame(r2, row.names = rownames(M)[!cc]), names(res)))
}
res$FDR <- p.adjust(res$P, "BH"); res$probe <- rownames(res)
res <- res[order(res$P), c("probe", "Estimate", "SE", "t", "P", "FDR")]
fwrite(res, file.path(out, "CpG_M_group_age_gender_all.csv"))
sel <- res[res$P < 0.05 & abs(res$Estimate) > 1, ]
fwrite(sel, file.path(out, "CpG_P0.05_absEstimate_gt1.csv"))
message(sprintf("tested %d CpGs; P < 0.05: %d; P < 0.05 & |Estimate| > 1: %d", nrow(res), sum(res$P < 0.05, na.rm = TRUE), nrow(sel)))
