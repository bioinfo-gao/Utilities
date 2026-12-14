#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 03  --  peak-set reduction across conditions: "if the longest peak covers > 80%, it represents the cluster"
# =============================================================================
#
# [Goal]
#   Peaks from different treatments/time points overlap with slightly different boundaries; avoid testing one region repeatedly
#   (Moro/Malek Treg project 2018-2020; Nat Immunol 2022).
#
# [Position in the workflow]
#   ENCODE IDR peaks from 01 (blacklist removed) → [03 this script] → reduced_peaks.bed
#   → count on reduced peaks and run DESeq2 (script 02, or 02_ChIPseq/03)
#
# [Input]
#   $1  peak_sheet.csv   condition, peak_file (condition = same treatment + same time point)
#   $2  output directory
#   $3  optional coverage threshold, default 0.8
#
# [Output]
#   reduced_peaks.bed          chr start end name source_condition
#   peak_reduction_audit.csv   number of peaks left after each step
#
# [Steps]
#   Step 1  within a condition: merge duplicated peaks
#   Step 2  across conditions: group overlapping peaks into clusters
#   Step 3  per cluster: keep only the longest peak, or keep all
#   Step 4  audit and output
#
# [Rule as written]  (Moro et al. EXPERIMENTAL PROCEDURES v.06, 2020-10-22)
#   Peaks of samples in one condition are merged; overlapping peaks across conditions form a cluster; if the longest
#   peak spans > 80% of the cluster range it represents the cluster, otherwise all peaks are kept. Result then: 197,363 peaks.
#   Lab meeting note 2018-08-03: in about 98% of clusters the widest single peak covers more than 80%.
#   The code implementing the rule is reconstructed.
#
# [Usage]  Rscript 03_reduce_peak_clusters_80pct.R peak_sheet.csv out 0.8
# =============================================================================


suppressPackageStartupMessages(library(GenomicRanges))

a <- commandArgs(TRUE)
sh <- read.csv(a[1], stringsAsFactors = FALSE)
out <- a[2]
cover <- if (length(a) >= 3) as.numeric(a[3]) else 0.8
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# Read the first three BED columns (start +1 to 1-based)
rd <- function(f) {
  x <- read.table(f, sep = "\t", stringsAsFactors = FALSE)[, 1:3]
  GRanges(x[, 1], IRanges(x[, 2] + 1, x[, 3]))
}


# Step 1 · Merge within condition ----------------------------------------------

per_cond <- lapply(split(sh$peak_file, sh$condition), function(fs) reduce(do.call(c, lapply(fs, rd))))
# Combine into one GRanges; each peak remembers its condition
pk <- do.call(c, unname(lapply(names(per_cond), function(n) {
  g <- per_cond[[n]]
  g$condition <- n
  g
})))


# Step 2 · Cluster across conditions -------------------------------------------

cl <- reduce(pk, with.revmap = TRUE)          # revmap: which peaks make up each cluster


# Step 3 · Decide per cluster --------------------------------------------------

keep <- vector("list", length(cl))            # Indices of peaks kept in each cluster
rep_longest <- logical(length(cl))            # Whether the cluster is represented by a single longest peak
w <- width(pk)
for (i in seq_along(cl)) {
  idx <- cl$revmap[[i]]
  if (length(idx) == 1) { keep[[i]] <- idx; rep_longest[i] <- TRUE; next }    # Single-peak clusters are kept as they are
  L <- idx[which.max(w[idx])]                 # Longest peak in the cluster
  if (w[L] / width(cl)[i] > cover) { keep[[i]] <- L; rep_longest[i] <- TRUE } else keep[[i]] <- idx
}
res <- pk[unlist(keep)]


# Step 4 · Audit and output ----------------------------------------------------

multi <- lengths(cl$revmap) > 1
audit <- data.frame(peaks_after_within_condition_merge = length(pk), clusters = length(cl),
                    singleton_clusters = sum(!multi), multi_peak_clusters = sum(multi),
                    multi_clusters_represented_by_longest = sum(rep_longest & multi),
                    multi_clusters_kept_all_peaks = sum(!rep_longest & multi),
                    frac_multi_by_longest = round(sum(rep_longest & multi) / max(1, sum(multi)), 4), final_peaks = length(res))
write.csv(audit, file.path(out, "peak_reduction_audit.csv"), row.names = FALSE)
print(t(audit))

write.table(data.frame(seqnames(res), start(res) - 1, end(res), paste0("peak", seq_along(res)), res$condition),
            file.path(out, "reduced_peaks.bed"), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
