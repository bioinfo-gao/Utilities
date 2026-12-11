#!/usr/bin/env Rscript
# Summarise an IPA "Diseases and Bio Functions" export by top-level category, as in the Oandy/Toborek report (2021-10-25).
# Evidence: original_recovered/10_*/c_*/Oandy_result-and-method-2021-10-25.docx: "The IPA results of 'Diseases and Bio
#   Functions' section was selected and organized according to top level category. The number of pathways under each
#   top-level category was counted. The largest adjusted P-value (Max_adjp) was selected as a conservative indication of this
#   top-level category."  Same report: IPA run at FDR < 0.25 (two comparisons also |log2FC| > 0.585); Canonical Pathways with
#   adj p < 0.25 & p < 0.05 sent to Cytoscape EnrichmentMap (not scripted here: interactive).
# My choices (not recorded): an annotation listed under several categories ("Categories" is comma-separated) counts once in
#   each; the category plot is a bar chart of counts coloured by -log10(Max_adjp).
# Usage: Rscript 06_... <ipa_diseases_bio_functions.txt (tab, IPA export)> <out_prefix> [adjp_cut=0.25]
suppressPackageStartupMessages({library(data.table); library(ggplot2)})
a <- commandArgs(TRUE); out <- a[2]; cut <- if (length(a) >= 3) as.numeric(a[3]) else 0.25
L <- readLines(a[1]); h <- grep("^Categories\t", L)[1]; stopifnot(!is.na(h))           # IPA puts a title/copyright line first
d <- fread(text = L[h:length(L)], sep = "\t", check.names = FALSE)
pc <- grep("B-H|adj", names(d), value = TRUE, ignore.case = TRUE)[1]
if (is.na(pc)) stop("no B-H corrected p-value column in the export (ask IPA to compute it)")
ann <- grep("Annotation", names(d), value = TRUE)[1]
d <- d[get(pc) < cut]
long <- d[, .(category = trimws(unlist(strsplit(Categories, ",")))), by = c(ann, pc)]
s <- long[, .(n_functions = uniqueN(get(ann)), Max_adjp = max(get(pc))), by = category][order(-n_functions)]
fwrite(s, paste0(out, "_top_level_category_summary.csv")); print(s)
g <- ggplot(s, aes(reorder(category, n_functions), n_functions, fill = -log10(Max_adjp))) + geom_col() + coord_flip() +
  theme_bw() + labs(x = NULL, y = sprintf("Functions with %s < %s", pc, cut), fill = "-log10(Max_adjp)")
ggsave(paste0(out, "_top_level_category_summary.pdf"), g, width = 8, height = 0.25 * nrow(s) + 2)
