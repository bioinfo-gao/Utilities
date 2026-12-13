#!/usr/bin/env Rscript
# =============================================================================
# 13_psi_definitions_three_tools.R  --  同一组读段，三个工具算出的 PSI 不同
# =============================================================================
#
# 【目标】
#   解释为什么三个工具要用不同的 dPSI 阈值（rMATS 0.3、LeafCutter 0.2-0.25、
#   MAJIQ 0.3），以及为什么 DSG 取三者并集。
#
# 【在流程中的位置】  独立的说明/计算小工具；结论体现在 03 的阈值设置里
#
# 【模型】 一个简单外显子跳跃事件，三类 junction 读段数
#   C1  上游外显子 → 目标 (cassette) 外显子
#   C2  上游外显子 → 下游外显子（跳过）
#   C3  目标外显子 → 下游外显子
#
# 【三种 PSI 定义】
#   rMATS       (C1 + C3) / (C1 + 2*C2 + C3)          Percent Spliced In
#   LeafCutter  (C1 + C3) / (C1 + C2 + C3)            intron cluster 内的使用比例
#   MAJIQ       C1 / (C1 + C2)  或  C3 / (C2 + C3)    Percent Selected Index，
#               一次只看一条 junction（source 或 target LSV）
#
# 【注意】
#   * 更早的 HTT 幻灯片把 LeafCutter 写成 C1/(C1+C2+C3)（只算一个内含子）；
#     这里用 2023 年版本，因为它能复算出例题。
#   * 真实的 rMATS 还按 junction 有效长度做归一化，这里是未归一化形式。
#
# 【用法】
#   Rscript 13_psi_definitions_three_tools.R C1 C2 C3 [C1' C2' C3']   # 第二组 = 处理组，输出 dPSI
#   Rscript 13_psi_definitions_three_tools.R --selftest
#
# 【来源】 20230621_SMN2_analysis_plan.pptx、202300914_SMN2_analysis_ZG*.pptx（2023）
# =============================================================================


# 步骤 1 · 三种公式 ------------------------------------------------------------

psi3 <- function(C1, C2, C3)
  c(rMATS        = (C1 + C3) / (C1 + 2 * C2 + C3),
    LeafCutter   = (C1 + C3) / (C1 + C2 + C3),
    MAJIQ_source = C1 / (C1 + C2),
    MAJIQ_target = C3 / (C2 + C3))


# 步骤 2 · 自测（幻灯片例题 SMN2 exon 7） --------------------------------------
# DMSO   C1=16 C2=20 C3=29  →  0.53 / 0.69 / 0.44 / 0.59
# RG7916 C1=54 C2=0  C3=79  →  全部为 1

a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  dmso <- psi3(16, 20, 29)
  risd <- psi3(54, 0, 79)
  print(round(rbind(DMSO = dmso, RG7916 = risd, dPSI = risd - dmso), 2))
  stopifnot(all.equal(unname(round(dmso, 2)), c(0.53, 0.69, 0.44, 0.59)), all(risd == 1))
  cat("selftest PASSED (slide values reproduced)\n")
  quit(status = 0)
}


# 步骤 3 · 用命令行给的读段数计算 ----------------------------------------------

x <- as.numeric(a)
stopifnot(length(x) %in% c(3, 6), !anyNA(x))
r <- rbind(control = psi3(x[1], x[2], x[3]))
if (length(x) == 6) r <- rbind(r, treatment = psi3(x[4], x[5], x[6]), dPSI = psi3(x[4], x[5], x[6]) - r[1, ])
print(round(r, 3))
