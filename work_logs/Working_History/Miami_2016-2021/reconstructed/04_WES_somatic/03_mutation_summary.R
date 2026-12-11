#!/usr/bin/env Rscript
# Downstream of the 2019 endometrial WES (George/Schlumbrecht) as described in the doc and e-mails 17e2e4247a8fe9e9/42d647409dd:
#  (1) merge VCF with ANNOVAR by CHROM/POS ; (2) keep FILTER == PASS ; (3) non-synonymous coding/splicing variants ;
#  (4) swab-vs-tissue concordance = Jaccard similarity of non-synonymous variant sets per patient
#      (reported: benign 0.332, low grade 0.109, high grade 0.087) ; (5) mutation burden two ways: number of mutated genes and
#      number of non-synonymous mutations, low vs high grade by t-test ; (6) oncoplot with maftools (recommended to D. Kwon 2021).
# Original R scripts (mutation_statistics1.R, calculate_mutation_burdon4.R) are not preserved -> reconstruction.
# Usage: Rscript 03_... <annot_dir with annotation_<sample>.hg38_multianno.csv> <sample_info.csv: sample,patient,source,grade> <out_dir>
suppressPackageStartupMessages({library(tidyverse)})
a <- commandArgs(TRUE); dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
info <- read.csv(a[2], stringsAsFactors = FALSE)
nonsyn <- c("nonsynonymous SNV", "stopgain", "stoploss", "frameshift deletion", "frameshift insertion",
            "nonframeshift deletion", "nonframeshift insertion", "startloss")
v <- map_dfr(info$sample, function(s) {
  f <- file.path(a[1], paste0("annotation_", s, ".hg38_multianno.csv"))
  read.csv(f, stringsAsFactors = FALSE) %>% mutate(sample = s)
}) %>% filter(ExonicFunc.refGene %in% nonsyn | Func.refGene %in% c("splicing", "exonic;splicing")) %>%
  mutate(key = paste(Chr, Start, Ref, Alt, sep = ":"))
# (PASS filtering happens before ANNOVAR if only *_filtered PASS records are converted; otherwise join the VCF FILTER column here.)
v <- left_join(v, info, by = "sample")
burden <- v %>% group_by(sample, patient, source, grade) %>% summarise(n_mut = n_distinct(key), n_genes = n_distinct(Gene.refGene), .groups = "drop")
write.csv(burden, file.path(a[3], "mutation_burden.csv"), row.names = FALSE)
for (src in unique(burden$source)) for (m in c("n_mut", "n_genes")) {
  b <- burden %>% filter(source == src, grade %in% c("low", "high"))
  if (length(unique(b$grade)) == 2 && all(table(b$grade) >= 2)) {
    tt <- t.test(reformulate("grade", m), data = b); message(sprintf("%s %s low vs high: p = %.3g", src, m, tt$p.value)) }
}
jac <- v %>% group_by(patient) %>% group_modify(function(d, k) {
  s <- split(d$key, d$source); if (length(s) < 2) return(tibble())
  tibble(jaccard = length(intersect(s[[1]], s[[2]])) / length(union(s[[1]], s[[2]])), n1 = length(s[[1]]), n2 = length(s[[2]]))
}) %>% left_join(distinct(info, patient, grade), by = "patient")
write.csv(jac, file.path(a[3], "swab_tissue_jaccard.csv"), row.names = FALSE)
print(jac %>% group_by(grade) %>% summarise(mean_jaccard = mean(jaccard), n = n()))
if (requireNamespace("maftools", quietly = TRUE)) {
  fs <- file.path(a[1], paste0("annotation_", info$sample, ".hg38_multianno.csv"))
  maf <- maftools::annovarToMaf(fs, refBuild = "hg38", tsbCol = NULL, table = "refGene", sep = ",")
  m <- maftools::read.maf(maf, clinicalData = info %>% rename(Tumor_Sample_Barcode = sample))
  pdf(file.path(a[3], "oncoplot_top25.pdf"), width = 10, height = 7)
  maftools::oncoplot(m, top = 25, clinicalFeatures = "grade", sortByAnnotation = TRUE); dev.off()
}
