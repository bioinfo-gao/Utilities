#!/usr/bin/env Rscript
# =============================================================================
# 04_WES_somatic / 03  --  mutation summary: burden, swab-tissue concordance, oncoplot
# =============================================================================
#
# [Goal]
#   Endometrial cancer WES (2019, George/Schlumbrecht):
#   (1) does mutation burden differ between low grade and high grade
#   (2) can swab sampling replace tissue sampling
#
# [Position in the workflow]
#   multianno CSV from 02_annovar.sh → [03 this script]
#
# [Input]
#   $1  annotation directory (annotation_<sample>.hg38_multianno.csv)
#   $2  sample_info.csv   sample, patient, source, grade(low|high)
#   $3  output directory
#
# [Output]  mutation_burden.csv, swab_tissue_jaccard.csv, oncoplot_top25.pdf
#
# [Steps]
#   Step 1  read all samples; keep nonsynonymous and splice-site variants
#   Step 2  mutation burden (two definitions) + low vs high grade t test
#   Step 3  Jaccard similarity of swab vs tissue for each patient
#   Step 4  maftools oncoplot (only if installed)
#
# [Caution]  This script applies no PASS filter: keep only FILTER == PASS records before ANNOVAR,
#   or carry the VCF FILTER column through to here.
#
# [Results then]  Jaccard: benign 0.332, low grade 0.109, high grade 0.087
#
# [Note]  The original R scripts (mutation_statistics1.R, calculate_mutation_burdon4.R) were not preserved;
#   rebuilt from documents and emails 17e2e4247a8fe9e9/42d647409dd; the oncoplot was recommended to D. Kwon in 2021.
#
# [Usage]  Rscript 03_mutation_summary.R annot_dir sample_info.csv out
# =============================================================================


suppressPackageStartupMessages({
  library(tidyverse)
})


# Step 1 · Read and filter variants --------------------------------------------

a <- commandArgs(TRUE)
dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
info <- read.csv(a[2], stringsAsFactors = FALSE)

# ANNOVAR function classes counted as nonsynonymous
nonsyn <- c("nonsynonymous SNV", "stopgain", "stoploss", "frameshift deletion", "frameshift insertion",
            "nonframeshift deletion", "nonframeshift insertion", "startloss")

v <- map_dfr(info$sample, function(s) {
  f <- file.path(a[1], paste0("annotation_", s, ".hg38_multianno.csv"))
  read.csv(f, stringsAsFactors = FALSE) %>% mutate(sample = s)
}) %>%
  filter(ExonicFunc.refGene %in% nonsyn | Func.refGene %in% c("splicing", "exonic;splicing")) %>%
  mutate(key = paste(Chr, Start, Ref, Alt, sep = ":"))     # Unique variant identifier
v <- left_join(v, info, by = "sample")


# Step 2 · Mutation burden -----------------------------------------------------
# Two definitions: number of mutations n_mut, number of affected genes n_genes

burden <- v %>%
  group_by(sample, patient, source, grade) %>%
  summarise(n_mut = n_distinct(key), n_genes = n_distinct(Gene.refGene), .groups = "drop")
write.csv(burden, file.path(a[3], "mutation_burden.csv"), row.names = FALSE)

# Swab and tissue tested separately; only when both grades have at least 2 samples
for (src in unique(burden$source)) for (m in c("n_mut", "n_genes")) {
  b <- burden %>% filter(source == src, grade %in% c("low", "high"))
  if (length(unique(b$grade)) == 2 && all(table(b$grade) >= 2)) {
    tt <- t.test(reformulate("grade", m), data = b)
    message(sprintf("%s %s low vs high: p = %.3g", src, m, tt$p.value))
  }
}


# Step 3 · Swab-tissue concordance ---------------------------------------------
# Jaccard = shared variants / union of both

jac <- v %>% group_by(patient) %>% group_modify(function(d, k) {
  s <- split(d$key, d$source)
  if (length(s) < 2) return(tibble())        # Skip patients with only one source
  tibble(jaccard = length(intersect(s[[1]], s[[2]])) / length(union(s[[1]], s[[2]])), n1 = length(s[[1]]), n2 = length(s[[2]]))
}) %>%
  left_join(distinct(info, patient, grade), by = "patient")
write.csv(jac, file.path(a[3], "swab_tissue_jaccard.csv"), row.names = FALSE)
print(jac %>% group_by(grade) %>% summarise(mean_jaccard = mean(jaccard), n = n()))


# Step 4 · oncoplot ------------------------------------------------------------

if (requireNamespace("maftools", quietly = TRUE)) {
  fs <- file.path(a[1], paste0("annotation_", info$sample, ".hg38_multianno.csv"))
  maf <- maftools::annovarToMaf(fs, refBuild = "hg38", tsbCol = NULL, table = "refGene", sep = ",")
  m <- maftools::read.maf(maf, clinicalData = info %>% rename(Tumor_Sample_Barcode = sample))
  pdf(file.path(a[3], "oncoplot_top25.pdf"), width = 10, height = 7)
  maftools::oncoplot(m, top = 25, clinicalFeatures = "grade", sortByAnnotation = TRUE)
  dev.off()
}
