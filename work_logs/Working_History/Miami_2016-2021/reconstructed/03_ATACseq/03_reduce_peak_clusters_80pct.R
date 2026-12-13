#!/usr/bin/env Rscript
# =============================================================================
# 03_ATACseq / 03  --  跨条件峰集精简："最长峰覆盖 > 80% 就用它代表整簇"
# =============================================================================
#
# 【目标】
#   不同处理/时间点的峰互相重叠但边界略有不同，避免把同一区域重复比较多次
#   （Moro/Malek Treg 项目 2018-2020；Nat Immunol 2022）。
#
# 【在流程中的位置】
#   01 的 ENCODE IDR peaks（已去黑名单） → 【03 本脚本】 → reduced_peaks.bed
#   → 在精简峰上计数做 DESeq2（02 脚本，或 02_ChIPseq/03）
#
# 【输入】
#   $1  peak_sheet.csv   condition, peak_file（condition = 同处理 + 同时间点）
#   $2  输出目录
#   $3  可选 覆盖率阈值，默认 0.8
#
# 【输出】
#   reduced_peaks.bed          chr start end 名称 来源条件
#   peak_reduction_audit.csv   每一步剩多少峰
#
# 【步骤】
#   步骤 1  同一条件内：重复的峰直接合并
#   步骤 2  跨条件：重叠峰归为一簇
#   步骤 3  逐簇决定：只留最长峰，还是全部保留
#   步骤 4  审计与输出
#
# 【规则原文】（Moro et al. EXPERIMENTAL PROCEDURES v.06, 2020-10-22）
#   同条件样本的峰合并；不同条件间重叠的峰视为一簇；若簇内最长峰占簇范围 > 80%，
#   用它代表该簇，否则簇内峰全部保留。当时得到 197,363 个峰。
#   组会记录 2018-08-03：约 98% 的簇能被最宽的单个峰覆盖 80% 以上。
#   规则的代码实现是重建的。
#
# 【用法】  Rscript 03_reduce_peak_clusters_80pct.R peak_sheet.csv out 0.8
# =============================================================================


suppressPackageStartupMessages(library(GenomicRanges))

a <- commandArgs(TRUE)
sh <- read.csv(a[1], stringsAsFactors = FALSE)
out <- a[2]
cover <- if (length(a) >= 3) as.numeric(a[3]) else 0.8
dir.create(out, showWarnings = FALSE, recursive = TRUE)

# 读 BED 前三列（起点 +1 转 1-based）
rd <- function(f) {
  x <- read.table(f, sep = "\t", stringsAsFactors = FALSE)[, 1:3]
  GRanges(x[, 1], IRanges(x[, 2] + 1, x[, 3]))
}


# 步骤 1 · 条件内合并 ----------------------------------------------------------

per_cond <- lapply(split(sh$peak_file, sh$condition), function(fs) reduce(do.call(c, lapply(fs, rd))))
# 合到一个 GRanges，每个峰记住自己来自哪个条件
pk <- do.call(c, unname(lapply(names(per_cond), function(n) {
  g <- per_cond[[n]]
  g$condition <- n
  g
})))


# 步骤 2 · 跨条件聚簇 ----------------------------------------------------------

cl <- reduce(pk, with.revmap = TRUE)          # revmap: 每个簇由哪几个峰组成


# 步骤 3 · 逐簇取舍 ------------------------------------------------------------

keep <- vector("list", length(cl))            # 每簇保留的峰下标
rep_longest <- logical(length(cl))            # 该簇是否由单个最长峰代表
w <- width(pk)
for (i in seq_along(cl)) {
  idx <- cl$revmap[[i]]
  if (length(idx) == 1) { keep[[i]] <- idx; rep_longest[i] <- TRUE; next }    # 单峰簇直接保留
  L <- idx[which.max(w[idx])]                 # 簇内最长峰
  if (w[L] / width(cl)[i] > cover) { keep[[i]] <- L; rep_longest[i] <- TRUE } else keep[[i]] <- idx
}
res <- pk[unlist(keep)]


# 步骤 4 · 审计与输出 ----------------------------------------------------------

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
