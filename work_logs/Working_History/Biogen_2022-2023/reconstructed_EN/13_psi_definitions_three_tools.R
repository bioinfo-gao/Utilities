#!/usr/bin/env Rscript
# =============================================================================
# 13_psi_definitions_three_tools.R  --  same reads, three tools give different PSI
# =============================================================================
#
# [Goal]
#   Explains why the three tools need different dPSI thresholds (rMATS 0.3, LeafCutter 0.2-0.25,
#   MAJIQ 0.3), and why DSGs are the union of the three.
#
# [Position in the workflow]  stand-alone explanation/calculator; its conclusion shows in the thresholds of 03
#
# [Model] a simple exon-skipping event with three junction read counts
#   C1  upstream exon → target (cassette) exon
#   C2  upstream exon → downstream exon (skipping)
#   C3  target exon → downstream exon
#
# [Three PSI definitions]
#   rMATS       (C1 + C3) / (C1 + 2*C2 + C3)          Percent Spliced In
#   LeafCutter  (C1 + C3) / (C1 + C2 + C3)            usage fraction within the intron cluster
#   MAJIQ       C1 / (C1 + C2)  or  C3 / (C2 + C3)    Percent Selected Index,
#               one junction at a time (source or target LSV)
#
# [Caution]
#   * An earlier HTT slide wrote LeafCutter as C1/(C1+C2+C3) (one intron only);
#     the 2023 version is used here because it reproduces the worked example.
#   * Real rMATS also normalizes by effective junction length; this is the unnormalized form.
#
# [Usage]
#   Rscript 13_psi_definitions_three_tools.R C1 C2 C3 [C1' C2' C3']   # second set = treatment, prints dPSI
#   Rscript 13_psi_definitions_three_tools.R --selftest
#
# [Source] 20230621_SMN2_analysis_plan.pptx, 202300914_SMN2_analysis_ZG*.pptx (2023)
# =============================================================================


# Step 1 · Three formulas ------------------------------------------------------

psi3 <- function(C1, C2, C3)
  c(rMATS        = (C1 + C3) / (C1 + 2 * C2 + C3),
    LeafCutter   = (C1 + C3) / (C1 + C2 + C3),
    MAJIQ_source = C1 / (C1 + C2),
    MAJIQ_target = C3 / (C2 + C3))


# Step 2 · Self-test (SMN2 exon 7 example from the slides) ---------------------
# DMSO   C1=16 C2=20 C3=29  →  0.53 / 0.69 / 0.44 / 0.59
# RG7916 C1=54 C2=0  C3=79  →  all equal 1

a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  dmso <- psi3(16, 20, 29)
  risd <- psi3(54, 0, 79)
  print(round(rbind(DMSO = dmso, RG7916 = risd, dPSI = risd - dmso), 2))
  stopifnot(all.equal(unname(round(dmso, 2)), c(0.53, 0.69, 0.44, 0.59)), all(risd == 1))
  cat("selftest PASSED (slide values reproduced)\n")
  quit(status = 0)
}


# Step 3 · Calculate from read counts given on the command line ----------------

x <- as.numeric(a)
stopifnot(length(x) %in% c(3, 6), !anyNA(x))
r <- rbind(control = psi3(x[1], x[2], x[3]))
if (length(x) == 6) r <- rbind(r, treatment = psi3(x[4], x[5], x[6]), dPSI = psi3(x[4], x[5], x[6]) - r[1, ])
print(round(r, 3))
