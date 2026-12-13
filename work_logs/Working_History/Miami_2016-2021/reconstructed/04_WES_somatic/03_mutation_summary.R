#!/usr/bin/env Rscript
# =============================================================================
# 04_WES_somatic / 03  --  突变汇总：负荷、拭子与组织一致性、oncoplot
# =============================================================================
#
# 【目标】
#   子宫内膜癌 WES（2019，George/Schlumbrecht）：
#   (1) 低级别与高级别的突变负荷是否不同
#   (2) 拭子 (swab) 能否代替组织 (tissue) 取样
#
# 【在流程中的位置】
#   02_annovar.sh 的 multianno CSV → 【03 本脚本】
#
# 【输入】
#   $1  注释目录（annotation_<样本>.hg38_multianno.csv）
#   $2  sample_info.csv   sample, patient, source, grade(low|high)
#   $3  输出目录
#
# 【输出】  mutation_burden.csv，swab_tissue_jaccard.csv，oncoplot_top25.pdf
#
# 【步骤】
#   步骤 1  读所有样本，保留非同义与剪接位点变异
#   步骤 2  突变负荷（两种算法）+ 低 vs 高级别 t 检验
#   步骤 3  每个患者拭子 vs 组织的 Jaccard 相似度
#   步骤 4  maftools oncoplot（装了才画）
#
# 【注意】  本脚本不做 PASS 过滤：应在 ANNOVAR 之前只保留 FILTER == PASS 的记录，
#   或在这里把 VCF 的 FILTER 列接进来。
#
# 【当年结果】  Jaccard：benign 0.332，low grade 0.109，high grade 0.087
#
# 【说明】  原 R 脚本（mutation_statistics1.R、calculate_mutation_burdon4.R）没有保存，
#   按文档和邮件 17e2e4247a8fe9e9/42d647409dd 重建；oncoplot 是 2021 年向 D. Kwon 推荐的。
#
# 【用法】  Rscript 03_mutation_summary.R annot_dir sample_info.csv out
# =============================================================================


suppressPackageStartupMessages({
  library(tidyverse)
})


# 步骤 1 · 读变异并过滤 --------------------------------------------------------

a <- commandArgs(TRUE)
dir.create(a[3], showWarnings = FALSE, recursive = TRUE)
info <- read.csv(a[2], stringsAsFactors = FALSE)

# 算作非同义的 ANNOVAR 功能类别
nonsyn <- c("nonsynonymous SNV", "stopgain", "stoploss", "frameshift deletion", "frameshift insertion",
            "nonframeshift deletion", "nonframeshift insertion", "startloss")

v <- map_dfr(info$sample, function(s) {
  f <- file.path(a[1], paste0("annotation_", s, ".hg38_multianno.csv"))
  read.csv(f, stringsAsFactors = FALSE) %>% mutate(sample = s)
}) %>%
  filter(ExonicFunc.refGene %in% nonsyn | Func.refGene %in% c("splicing", "exonic;splicing")) %>%
  mutate(key = paste(Chr, Start, Ref, Alt, sep = ":"))     # 变异唯一标识
v <- left_join(v, info, by = "sample")


# 步骤 2 · 突变负荷 ------------------------------------------------------------
# 两种算法：突变个数 n_mut、受累基因数 n_genes

burden <- v %>%
  group_by(sample, patient, source, grade) %>%
  summarise(n_mut = n_distinct(key), n_genes = n_distinct(Gene.refGene), .groups = "drop")
write.csv(burden, file.path(a[3], "mutation_burden.csv"), row.names = FALSE)

# 拭子和组织分开检验；两个级别都至少 2 个样本才做
for (src in unique(burden$source)) for (m in c("n_mut", "n_genes")) {
  b <- burden %>% filter(source == src, grade %in% c("low", "high"))
  if (length(unique(b$grade)) == 2 && all(table(b$grade) >= 2)) {
    tt <- t.test(reformulate("grade", m), data = b)
    message(sprintf("%s %s low vs high: p = %.3g", src, m, tt$p.value))
  }
}


# 步骤 3 · 拭子与组织一致性 ----------------------------------------------------
# Jaccard = 共有变异数 / 两者并集

jac <- v %>% group_by(patient) %>% group_modify(function(d, k) {
  s <- split(d$key, d$source)
  if (length(s) < 2) return(tibble())        # 只有一种来源的患者跳过
  tibble(jaccard = length(intersect(s[[1]], s[[2]])) / length(union(s[[1]], s[[2]])), n1 = length(s[[1]]), n2 = length(s[[2]]))
}) %>%
  left_join(distinct(info, patient, grade), by = "patient")
write.csv(jac, file.path(a[3], "swab_tissue_jaccard.csv"), row.names = FALSE)
print(jac %>% group_by(grade) %>% summarise(mean_jaccard = mean(jaccard), n = n()))


# 步骤 4 · oncoplot ------------------------------------------------------------

if (requireNamespace("maftools", quietly = TRUE)) {
  fs <- file.path(a[1], paste0("annotation_", info$sample, ".hg38_multianno.csv"))
  maf <- maftools::annovarToMaf(fs, refBuild = "hg38", tsbCol = NULL, table = "refGene", sep = ",")
  m <- maftools::read.maf(maf, clinicalData = info %>% rename(Tumor_Sample_Barcode = sample))
  pdf(file.path(a[3], "oncoplot_top25.pdf"), width = 10, height = 7)
  maftools::oncoplot(m, top = 25, clinicalFeatures = "grade", sortByAnnotation = TRUE)
  dev.off()
}
