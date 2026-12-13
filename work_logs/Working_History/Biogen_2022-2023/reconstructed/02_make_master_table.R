#!/usr/bin/env Rscript
# =============================================================================
# 02_make_master_table.R  --  把三个剪接工具的结果合并成一张表，再做预过滤
# =============================================================================
#
# 【目标】
#   一个对比（处理 vs 对照）跑完 rMATS / LeafCutter / MAJIQ 后，三者的输出格式
#   完全不同。本脚本把它们整理成统一的列名，纵向拼成 "master table"。
#
# 【在流程中的位置】
#   01_run_splicing_3tools.sh   跑三个工具，每个对比一个目录
#            ↓
#   02  本脚本                   每个对比运行一次
#            ↓
#   filteredevents_*.csv  →  03_dsg_gene_summary.R        （多个对比汇总到基因层面）
#   *_master_table.csv    →  08_on_target_eoi_vs_dsg.R    （查 HTT on-target 外显子）
#
# 【输入】 --in_dir 下的三个子目录，缺哪个就跳过哪个
#   rmats/       {A3SS,A5SS,MXE,RI,SE}.MATS.JCEC.txt
#   leafcutter/  cluster_significance.txt, effect_sizes.txt, leafviz.Rdata
#   majiq_v1/    cutoff_<c>_reference_alternative.deltapsi.tsv（每个 cutoff 一个）
#
# 【输出】 写到 --out_dir
#   <prefix>_master_table.csv          全部事件，未过滤
#   filteredevents_<prefix>_<阈值>.csv  通过预过滤的行
#   filter_audit_<prefix>.tsv          每个工具过滤前后的行数
#
# 【步骤】
#   步骤 0  加载包、读命令行参数
#   步骤 1  两个小工具函数
#   步骤 2  读 rMATS
#   步骤 3  读 LeafCutter
#   步骤 4  读 MAJIQ
#   步骤 5  三者纵向合并，写 master table
#   步骤 6  按各工具自己的证据标准预过滤，写过滤结果和审计表
#
# 【读结果前必看：两个列在三个工具间含义不一致】
#   PSI_1 / PSI_2   rMATS: PSI_1 = reference,   PSI_2 = alternative
#                   LeafCutter、MAJIQ: PSI_1 = alternative, PSI_2 = reference
#                   （2022 年原脚本即如此，这里照原样保留）
#   dPSI 的正负号    rMATS 是 reference - alternative；
#                   跨工具比较时只用 abs(dPSI)，要看方向先逐工具确认
#
# 【用法】
#   Rscript 02_make_master_table.R --in_dir out/CMP_vs_DMSO \
#           --out_dir filt --out_prefix CMP_vs_DMSO
#
# 【来源】 重建自 sub.make_master_table_v2.R / _ZG.R / _ZG_03_29.R（2022-02 至 03）。
#          保留原逻辑，去掉本地路径和调试代码；过滤审计表是重建时新增的。
# =============================================================================


# 步骤 0 · 加载包、读命令行参数 ------------------------------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # dplyr / tidyr / stringr / purrr：表格整理
  library(data.table)   # fread / fwrite / rbindlist：大文件读写与拼接
  library(glue)         # "{变量}" 式字符串拼接
})

# 解析 --key value 或 --key=value，不依赖 optparse。
#   defaults  参数名与默认值；默认值为 NA 表示必填
#   返回值     同结构的 list，数值型默认值对应的输入会转成数值
parse_cli <- function(defaults) {
  a <- commandArgs(TRUE)
  o <- defaults
  i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i])
    v <- NA
    if (grepl("=", k)) {                      # --key=value 写法
      v <- sub("^[^=]*=", "", k)
      k <- sub("=.*$", "", k)
    } else {                                  # --key value 写法，多吃一个词
      v <- a[i + 1]
      i <- i + 1
    }
    if (!k %in% names(defaults)) stop("unknown option --", k)   # 拼错参数名直接报错
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v
    i <- i + 1
  }
  # 仍为 NA 的就是漏给的必填参数
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}

opt <- parse_cli(list(
  in_dir        = NA_character_,       # 必填：含 rmats/ leafcutter/ majiq_v1/ 的目录
  out_dir       = "",                  # 不给则写回 in_dir
  out_prefix    = NA_character_,       # 必填：对比名，用于输出文件名
  majiq_cutoffs = "0.1 0.2 0.3 0.4",   # 要读入的 MAJIQ dPSI cutoff
  min_dpsi      = 0.1,                 # 过滤：三个工具共用的 |dPSI| 下限
  max_fdr       = 0.05,                # 过滤：rMATS、LeafCutter 的 FDR 上限
  min_M         = 50,                  # 过滤：rMATS 支持读段数下限
  min_pdpsi     = 0.9                  # 过滤：MAJIQ 的 P(dPSI) 下限
))

if (!nzchar(opt$out_dir)) opt$out_dir <- opt$in_dir
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

cuts <- unlist(strsplit(opt$majiq_cutoffs, "[ ,;]+"))   # "0.1 0.2" -> c("0.1", "0.2")


# 步骤 1 · 工具函数 ------------------------------------------------------------

# rMATS 把各重复的值写在一个格子里（"12,15,9"），这里取平均
mean_csv <- function(x)
  vapply(strsplit(as.character(x), ","), function(v) mean(as.numeric(v), na.rm = TRUE), 0)

# 各工具特有的列不想丢，又不能让合并表有几十个稀疏列：
# 把 key 以外的所有列压成一列 Event_info，格式 "列名:值|列名:值"
collapse_info <- function(df, key) {
  df[] <- Map(function(n, v) paste0(n, ":", v), names(df), df)       # 每个值带上列名
  # key 列要拿来 join，去掉前缀并还原成原来的类型
  df[[key]] <- type.convert(sub(paste0("^", key, ":"), "", df[[key]]), as.is = TRUE)
  tidyr::unite(df, "Event_info", -all_of(key), sep = "|")
}

parts <- list()   # 步骤 2-4 各放入一张表，步骤 5 合并


# 步骤 2 · rMATS ---------------------------------------------------------------
# 一行 = 一个剪接事件。五类事件各一个文件。
# 用 JCEC 版本（junction 读段 + 外显子内部读段），不是只计 junction 的 JC 版本。

rm_dir <- file.path(opt$in_dir, "rmats")
if (dir.exists(rm_dir)) {
  ev <- c("A3SS", "A5SS", "MXE", "RI", "SE")   # 3'/5' 位点改变、互斥外显子、内含子保留、外显子跳跃
  parts$rmats <- rbindlist(lapply(ev, function(e) {

    f <- as.data.frame(fread(file.path(rm_dir, glue("{e}.MATS.JCEC.txt"))))
    names(f) <- make.unique(names(f))          # rMATS 有两个 ID 列，重名的改成 ID.1

    f <- f %>%
      mutate(
        Event     = e,
        Algorithm = "rmats",
        # M = 支持强度：两组的 inclusion (IJC) / skipping (SJC) 平均读段数里取最大
        M         = pmax(mean_csv(IJC_SAMPLE_1), mean_csv(IJC_SAMPLE_2),
                         mean_csv(SJC_SAMPLE_1), mean_csv(SJC_SAMPLE_2)),
        PSI_1     = mean_csv(IncLevel1),       # 组 1 = b1 = reference（见 01 脚本）
        PSI_2     = mean_csv(IncLevel2)        # 组 2 = b2 = alternative
      ) %>%
      rename(dPSI = IncLevelDifference)        # 组 1 - 组 2

    # 通用列单独保留，其余（外显子坐标等）压进 Event_info
    keep <- c("chr", "strand", "geneSymbol", "GeneID", "Event", "Algorithm",
              "FDR", "PValue", "dPSI", "M", "PSI_1", "PSI_2")
    info <- collapse_info(f %>% select(-any_of(c(keep, "ID.1"))), "ID")

    f %>%
      left_join(info, by = "ID") %>%
      select(all_of(keep), Event_info)
  }))
}


# 步骤 3 · LeafCutter ----------------------------------------------------------
# 一行 = 一个内含子。显著性是按 cluster（共享剪接位点的一组内含子）算的，
# dPSI 是按内含子算的，所以要用 cluster ID 把三张表接起来。

lc_dir <- file.path(opt$in_dir, "leafcutter")
if (dir.exists(lc_dir)) {

  # 3a. cluster 级显著性
  cs <- fread(file.path(lc_dir, "leafcutter_ds_res_cluster_significance.txt"))
  message("LeafCutter clusters not 'Success': ", sum(cs$status != "Success"))
  cs <- drop_na(cs)                            # 没检验成的 cluster 没有 p 值，在此去掉

  # 3b. 内含子级效应量。intron 列形如 chr:start:end:clu_N_strand，取第 1、4 段得 cluster ID
  es <- fread(file.path(lc_dir, "leafcutter_ds_res_effect_sizes.txt"))
  es$cluster <- paste0(str_split_fixed(es$intron, ":", 5)[, 1], ":",
                       str_split_fixed(es$intron, ":", 5)[, 4])

  # 3c. cluster 的基因注释，来自 leafviz 的 .Rdata（load 后得到对象 `clusters`）
  load(file.path(lc_dir, "leafviz.Rdata"))
  an <- clusters %>%
    mutate(cluster = paste0(str_split_fixed(coord, ":", 2)[, 1], ":", clusterID),
           gene    = gsub("</?i>", "", gene)) %>%   # 基因名带 <i> 斜体标签，去掉
    select(-clusterID, -FDR)

  # 3d. 三表合并，改成通用列名
  lc <- es %>%
    full_join(cs, by = "cluster") %>%
    full_join(an, by = "cluster") %>%
    transmute(
      intron,
      geneSymbol            = gene,
      Event                 = cluster,
      FDR                   = p.adjust,
      PValue                = p,
      dPSI                  = deltapsi,
      M                     = status,          # 注意：这里 M 是检验状态文字，不是读段数
      PSI_1                 = alternative,
      PSI_2                 = reference,
      Annotation_leafcutter = annotation,
      chr                   = str_split_fixed(coord, ":", 2)[, 1],
      strand                = str_split_fixed(intron, ":", 5)[, 5],
      Algorithm             = "leafcutter"
    ) %>%
    filter(FDR < 1)                            # 去掉 FDR = 1 和缺失的行

  parts$leafcutter <- lc %>%
    mutate(Event_info = paste0("intron:", intron)) %>%
    select(-intron)
}


# 步骤 4 · MAJIQ v1 ------------------------------------------------------------
# 原始输出一行 = 一个 LSV（local splicing variation，局部剪接变异），
# 行内用 ";" 装着多条 junction 的值；这里展开成一行 = 一条 junction。
# 每个 dPSI cutoff 一个文件，全部读入并用 Cutoff_dPSI 列区分，
# 因此同一条 junction 在结果里会出现多次。

mj_dir <- file.path(opt$in_dir, "majiq_v1")
if (dir.exists(mj_dir)) {
  parts$majiq <- rbindlist(setNames(lapply(cuts, function(ct) {

    m <- fread(file.path(mj_dir, glue("cutoff_{ct}_reference_alternative.deltapsi.tsv")))

    # 4a. 改列名，并由三个布尔列归出事件类型
    m <- m %>%
      rename(geneSymbol = `#Gene Name`, GeneID = `Gene ID`, Event = `LSV ID`) %>%
      mutate(
        Algorithm  = "majiq",
        Event_type = case_when(                # A5SS / A3SS：5'/3' 位点改变；ES：外显子跳跃
          A5SS & !A3SS & !ES ~ "A5SS",
          A3SS & !A5SS & !ES ~ "A3SS",
          ES   & !A3SS & !A5SS ~ "ES",
          A5SS & A3SS & !ES  ~ "A5SS_A3SS",
          A5SS & ES   & !A3SS ~ "A5SS_ES",
          A3SS & ES   & !A5SS ~ "A3SS_ES",
          A3SS & A5SS & ES   ~ "A5SS_A3SS_ES",
          TRUE               ~ "MXE/RI"        # 三者都不是
        )
      )

    # 4b. 把 ";" 分隔的多值列展开，一条 junction 一行
    ex <- m %>%
      select(Event,
             dPSI        = `E(dPSI) per LSV junction`,
             PSI_1       = `alternative E(PSI)`,
             PSI_2       = `reference E(PSI)`,
             Junc_coords = `Junctions coords`,
             PdPSI       = matches("^P\\(.*>")) %>%   # P(|dPSI| > cutoff)，列名随 cutoff 变
      separate_rows(dPSI, PSI_1, PSI_2, Junc_coords, PdPSI, sep = ";") %>%
      mutate(across(c(dPSI, PSI_1, PSI_2, PdPSI), as.numeric))

    # 4c. LSV 级信息压进 Event_info，再和展开后的 junction 行接回去
    info <- collapse_info(m %>% select(Event, `LSV Type`, `Exons coords`, `IR coords`), "Event")

    m %>%
      select(chr, strand, geneSymbol, GeneID, Event, Event_type, Algorithm) %>%
      full_join(ex, by = "Event") %>%
      left_join(info, by = "Event")

  }), cuts), idcol = "Cutoff_dPSI", fill = TRUE)

  parts$majiq$Cutoff_dPSI <- as.numeric(parts$majiq$Cutoff_dPSI)
}


# 步骤 5 · 合并成 master table -------------------------------------------------
# fill = TRUE：某工具没有的列填 NA（如 PdPSI 只有 MAJIQ 有）

stopifnot(length(parts) > 0)                   # 三个子目录一个都没找到
master <- rbindlist(parts, fill = TRUE)

fwrite(master, file.path(opt$out_dir, glue("{opt$out_prefix}_master_table.csv")))
message(glue("master table: {nrow(master)} rows; by algorithm: "),
        paste(capture.output(print(table(master$Algorithm))), collapse = " "))


# 步骤 6 · 预过滤与审计 --------------------------------------------------------
# 三个工具的统计量不同，所以各用各的标准：
#   rMATS       |dPSI| >= 0.1, FDR < 0.05, M >= 50
#   LeafCutter  |dPSI| >= 0.1, FDR < 0.05
#   MAJIQ       |dPSI| >= 0.1, P(dPSI) >= 0.9
# 更严的 |dPSI| 阈值在 03 脚本里再加。

flt <- master %>% filter(
  # M 列混有 LeafCutter 的状态文字，整列是字符型，比较前要转回数值
  (Algorithm == "rmats"      & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr &
                               suppressWarnings(as.numeric(M)) >= opt$min_M) |
  (Algorithm == "leafcutter" & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr) |
  (Algorithm == "majiq"      & abs(dPSI) >= opt$min_dpsi & PdPSI >= opt$min_pdpsi))

# 阈值写进文件名，03 脚本按这个命名规则找文件
tag <- glue("dPSI{opt$min_dpsi}_padj{opt$max_fdr}_M{opt$min_M}_EdPSI{opt$min_dpsi}_PdPSI{opt$min_pdpsi}")
fwrite(flt, file.path(opt$out_dir, glue("filteredevents_{opt$out_prefix}_{tag}.csv")))

# 审计表：每个工具过滤前后各多少行
audit <- full_join(count(master, Algorithm, name = "rows_before"),
                   count(flt,    Algorithm, name = "rows_after"),
                   by = "Algorithm")
fwrite(audit, file.path(opt$out_dir, glue("filter_audit_{opt$out_prefix}.tsv")), sep = "\t")
print(audit)
