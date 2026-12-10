#!/usr/bin/env Rscript
# PSI of a simple exon-skipping event as defined by rMATS, LeafCutter and MAJIQ, from three junction read counts:
#   C1 = upstream exon -> cassette exon,  C2 = upstream -> downstream exon (skipping),  C3 = cassette -> downstream exon
# Source: slides 04_Presentations/20230621_SMN2_analysis_plan.pptx and 202300914_SMN2_analysis_ZG*.pptx (2023):
#   rMATS      (C1 + C3) / (C1 + 2*C2 + C3)          "Percent Spliced In"
#   LeafCutter (C1 + C3) / (C1 + C2 + C3)            "Percent Spliced In" (intron-cluster usage)
#   MAJIQ      C1 / (C1 + C2)  or  C3 / (C2 + C3)    "Percent Selected Index", one junction at a time (source or target LSV)
#   worked example SMN2 exon 7: DMSO C1=16 C2=20 C3=29 -> 0.53 / 0.69 / 0.44 or 0.59 ; RG7916 C1=54 C2=0 C3=79 -> 1 / 1 / 1
# Caveats: the earlier HTT slide (HTT_20220713/0718/0816) writes LeafCutter as C1/(C1+C2+C3) (usage of ONE intron of the
# cluster); the 2023 formula above is the one that reproduces the worked example.  Real rMATS also normalises inclusion
# vs skipping counts by effective junction length; the slide formula is the unnormalised form.
# Point of the slide: the same reads give different PSI -> dPSI thresholds are tool-specific (rMATS 0.3, LeafCutter 0.2-0.25,
# MAJIQ 0.3), and DSGs are the union of the three tools.
# Usage: Rscript 13_psi_definitions_three_tools.R C1 C2 C3 [C1' C2' C3']   (second triple = treatment -> dPSI)
#        Rscript 13_psi_definitions_three_tools.R --selftest
psi3 <- function(C1, C2, C3) c(rMATS = (C1 + C3) / (C1 + 2 * C2 + C3), LeafCutter = (C1 + C3) / (C1 + C2 + C3),
                               MAJIQ_source = C1 / (C1 + C2), MAJIQ_target = C3 / (C2 + C3))
a <- commandArgs(TRUE)
if (length(a) && a[1] == "--selftest") {
  dmso <- psi3(16, 20, 29); risd <- psi3(54, 0, 79)
  print(round(rbind(DMSO = dmso, RG7916 = risd, dPSI = risd - dmso), 2))
  stopifnot(all.equal(unname(round(dmso, 2)), c(0.53, 0.69, 0.44, 0.59)), all(risd == 1))
  cat("selftest PASSED (slide values reproduced)\n"); quit(status = 0)
}
x <- as.numeric(a); stopifnot(length(x) %in% c(3, 6), !anyNA(x))
r <- rbind(control = psi3(x[1], x[2], x[3]))
if (length(x) == 6) r <- rbind(r, treatment = psi3(x[4], x[5], x[6]), dPSI = psi3(x[4], x[5], x[6]) - r[1, ])
print(round(r, 3))
