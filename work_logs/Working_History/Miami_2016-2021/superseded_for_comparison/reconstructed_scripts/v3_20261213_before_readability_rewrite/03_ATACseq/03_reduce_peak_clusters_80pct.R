#!/usr/bin/env Rscript
# ATAC-seq peak-set reduction across treatments/time points (Moro/Malek Treg project, 2018-2020; Nat Immunol 2022).
# Evidence: Moro et al. EXPERIMENTAL PROCEDURES v.06 (2020-10-22), "ATAC-seq sequences processing":
#   "peaks obtained from samples in the same treatment and at the same time point were merged together. For peaks obtained from
#    different treatment and time conditions, we considered peaks that overlap with each other as a cluster. Next, if the longest
#    peak within the cluster occupied more than 80% of the cluster range, we used the longest peak to represent the cluster.
#    Otherwise, all the peaks within the cluster were retained. After this step, we obtained 197,363 ATAC-seq peaks."
#   Meeting notes 2018-08-03: "for about ~98% the clusters of overlapping regions ... can be covered by the broadest individual
#    peak with more than 80% coverage"; motivation = avoid comparing duplicated peaks across batches/time points.
# Input peaks are ENCODE-pipeline IDR peaks (already blacklist-filtered). Implementation of the rule is reconstructed.
# Usage: Rscript 03_... <peak_sheet.csv: condition,peak_file> <out_dir> [cover=0.8]
suppressPackageStartupMessages(library(GenomicRanges))
a <- commandArgs(TRUE); sh <- read.csv(a[1], stringsAsFactors = FALSE); out <- a[2]; cover <- if (length(a) >= 3) as.numeric(a[3]) else 0.8
dir.create(out, showWarnings = FALSE, recursive = TRUE)
rd <- function(f) { x <- read.table(f, sep = "\t", stringsAsFactors = FALSE)[, 1:3]; GRanges(x[, 1], IRanges(x[, 2] + 1, x[, 3])) }
# 1) within a condition (same treatment + time point): merge replicates' peaks
per_cond <- lapply(split(sh$peak_file, sh$condition), function(fs) reduce(do.call(c, lapply(fs, rd))))
pk <- do.call(c, unname(lapply(names(per_cond), function(n) { g <- per_cond[[n]]; g$condition <- n; g })))
# 2) across conditions: overlapping peaks form a cluster
cl <- reduce(pk, with.revmap = TRUE)
keep <- vector("list", length(cl)); rep_longest <- logical(length(cl))
w <- width(pk)
for (i in seq_along(cl)) {
  idx <- cl$revmap[[i]]
  if (length(idx) == 1) { keep[[i]] <- idx; rep_longest[i] <- TRUE; next }
  L <- idx[which.max(w[idx])]
  if (w[L] / width(cl)[i] > cover) { keep[[i]] <- L; rep_longest[i] <- TRUE } else keep[[i]] <- idx
}
res <- pk[unlist(keep)]
multi <- lengths(cl$revmap) > 1
audit <- data.frame(peaks_after_within_condition_merge = length(pk), clusters = length(cl),
                    singleton_clusters = sum(!multi), multi_peak_clusters = sum(multi),
                    multi_clusters_represented_by_longest = sum(rep_longest & multi),
                    multi_clusters_kept_all_peaks = sum(!rep_longest & multi),
                    frac_multi_by_longest = round(sum(rep_longest & multi) / max(1, sum(multi)), 4), final_peaks = length(res))
write.csv(audit, file.path(out, "peak_reduction_audit.csv"), row.names = FALSE); print(t(audit))
write.table(data.frame(seqnames(res), start(res) - 1, end(res), paste0("peak", seq_along(res)), res$condition),
            file.path(out, "reduced_peaks.bed"), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
# Next: count reads per reduced peak (summarizeOverlaps, as in 02_ChIPseq/03_*.R or 03_ATACseq/02_*.R) and DESeq2.
