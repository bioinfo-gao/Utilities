#!/usr/bin/env Rscript
# =============================================================================
# 01_bulk_RNAseq / 06  --  summarize IPA "Diseases and Functions" results by top-level category
# =============================================================================
#
# [Goal]
#   The IPA "Diseases and Bio Functions" export has hundreds or thousands of rows; count by top-level category
#   and give each category a conservative significance value (Oandy/Toborek report, 2021-10-25).
#   IPA = Ingenuity Pathway Analysis (web-based analysis software).
#
# [Position in the workflow]
#   DE table from 02 → IPA web (manual) → export txt → [06 this script]
#
# [Input]
#   $1  txt exported from IPA (tab-separated)
#   $2  output prefix
#   $3  adjusted p threshold, default 0.25
#
# [Output]  <prefix>_top_level_category_summary.csv / .pdf
#
# [Steps]
#   Step 1  locate the real header line and read the table
#   Step 2  filter and split entries with multiple categories
#   Step 3  summarize by category and plot
#
# [Definitions]
#   n_functions  number of function entries in the category
#   Max_adjp     largest adjusted p in the category (conservative representative value)
#   My own rule (not recorded at the time): an entry listed under several categories counts once in each
#
# [Usage]
#   Rscript 06_ipa_disease_function_categories.R ipa_diseases_bio_functions.txt ipa/X_vs_Y 0.25
#
# [Source] Oandy_result-and-method-2021-10-25.docx. Same report: IPA used FDR<0.25
#          (two comparisons also required |log2FC|>0.585); Canonical Pathways with adj p<0.25 and p<0.05 went to
#          Cytoscape EnrichmentMap (interactive, not scripted).
# =============================================================================


suppressPackageStartupMessages({
  library(data.table)   # Read tables and summarize by group
  library(ggplot2)
})


# Step 1 · Read the IPA export -------------------------------------------------

a <- commandArgs(TRUE)
out <- a[2]
cut <- if (length(a) >= 3) as.numeric(a[3]) else 0.25

L <- readLines(a[1])
h <- grep("^Categories\t", L)[1]                        # IPA puts title/copyright lines above the header
stopifnot(!is.na(h))
d <- fread(text = L[h:length(L)], sep = "\t", check.names = FALSE)

pc <- grep("B-H|adj", names(d), value = TRUE, ignore.case = TRUE)[1]     # Adjusted p column (name varies between versions)
if (is.na(pc)) stop("no B-H corrected p-value column in the export (ask IPA to compute it)")
ann <- grep("Annotation", names(d), value = TRUE)[1]                     # Function annotation column


# Step 2 · Filter and split categories -----------------------------------------

d <- d[get(pc) < cut]
# "Categories" is comma-separated multi-value; split into one category per row
long <- d[, .(category = trimws(unlist(strsplit(Categories, ",")))), by = c(ann, pc)]


# Step 3 · Summarize and plot --------------------------------------------------

s <- long[, .(n_functions = uniqueN(get(ann)), Max_adjp = max(get(pc))), by = category][order(-n_functions)]
fwrite(s, paste0(out, "_top_level_category_summary.csv"))
print(s)

g <- ggplot(s, aes(reorder(category, n_functions), n_functions, fill = -log10(Max_adjp))) +
  geom_col() +
  coord_flip() +
  theme_bw() +
  labs(x = NULL, y = sprintf("Functions with %s < %s", pc, cut), fill = "-log10(Max_adjp)")
ggsave(paste0(out, "_top_level_category_summary.pdf"), g, width = 8, height = 0.25 * nrow(s) + 2)
