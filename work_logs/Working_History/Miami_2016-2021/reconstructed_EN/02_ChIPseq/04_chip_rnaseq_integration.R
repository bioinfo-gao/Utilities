#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 04  --  RNA-seq x H3K27ac x H3K27me3 three-way classification
# =============================================================================
#
# [Goal]
#   Briegel lab (LBH in MCF7, 2020-10): do up-regulated genes show a gain of the activating mark /
#   loss of the repressive mark, and the reverse for down-regulated genes.
#
# [Position in the workflow]
#   RNA differential table + two ChIP differential tables (from the PI, one region per row, no replicates) → [04 this script]
#   → IPA (web)
#
# [Expected biological pairing]
#   RNA up    ↔  H3K27ac up    and/or  H3K27me3 down
#   RNA down  ↔  H3K27ac down  and/or  H3K27me3 up
#
# [Input] positional arguments
#   $1  rna_DE.csv   gene_name, log2FoldChange, padj
#   $2  ac.csv       gene, log2ratio[, region]
#   $3  me3.csv      gene, log2ratio[, region]
#   $4  output directory
#   Optional $5 prefix(MCF7)  $6 rna_padj(0.05)  $7 chip_min_abs_log2(0)
#
# [Output]
#   <prefix>_DE_{up,down}_Ac_{up,down}[_me3_{down,up}].csv   6 combinations
#   venn_overlap_counts.csv                                  counts behind the Venn diagrams
#   IPA_input_RNA_and_(Ac_or_me3).csv
#
# [Steps]
#   Step 1  read tables, define RNA up/down genes
#   Step 2  collapse ChIP regions to a per-gene direction
#   Step 3  overlap tables for 6 combinations
#   Step 4  Venn counts
#   Step 5  IPA input (three-way overlap too small; use RNA ∩ (Ac ∪ me3), 2020-10-21)
#
# [My own rules] (not recorded then)  RNA DE = padj < 0.05; a ChIP gene is "up" if the log2 ratios of all
#   its regions are > 0, "down" if all < 0, "mixed" otherwise.
#
# [Usage]
#   Rscript 04_chip_rnaseq_integration.R rna_DE.csv h3k27ac.csv h3k27me3.csv integ MCF7
#
# [Source] email exchange 2020-09-25 to 10-21
#   (original_recovered/10_*/d_*/2020-10_Briegel_ChIPseq_x_RNAseq_integration.txt)
# =============================================================================


# Step 1 · Read tables and group RNA genes -------------------------------------

a <- commandArgs(TRUE)
rna <- read.csv(a[1], stringsAsFactors = FALSE)
ac <- read.csv(a[2], stringsAsFactors = FALSE)
me <- read.csv(a[3], stringsAsFactors = FALSE)
out <- a[4]
pre <- if (length(a) >= 5) a[5] else "MCF7"
rp <- if (length(a) >= 6) as.numeric(a[6]) else 0.05      # RNA padj threshold
cmin <- if (length(a) >= 7) as.numeric(a[7]) else 0       # Lower bound of ChIP |log2 ratio|
dir.create(out, showWarnings = FALSE, recursive = TRUE)

rna <- rna[!is.na(rna$padj) & rna$padj < rp & !is.na(rna$log2FoldChange), ]
de_up <- unique(rna$gene_name[rna$log2FoldChange > 0])
de_dn <- unique(rna$gene_name[rna$log2FoldChange < 0])


# Step 2 · ChIP regions → per-gene direction -----------------------------------
# Returns a named vector: gene → "up" / "down" / "mixed"

chip_dir <- function(t, nm) {
  t <- t[!is.na(t$log2ratio) & abs(t$log2ratio) > cmin & t$gene != "", ]
  s <- tapply(t$log2ratio, t$gene, function(v) if (all(v > 0)) "up" else if (all(v < 0)) "down" else "mixed")
  message(nm, ": ", paste(names(table(s)), table(s), sep = "=", collapse = " "))
  s
}
acd <- chip_dir(ac, "H3K27ac genes")
med <- chip_dir(me, "H3K27me3 genes")

sets <- list(DE_up = de_up, DE_down = de_dn,
             Ac_up = names(acd)[acd == "up"], Ac_down = names(acd)[acd == "down"],
             me3_up = names(med)[med == "up"], me3_down = names(med)[med == "down"])


# Step 3 · 6 combinations ------------------------------------------------------
# The first 3 are the down direction, the last 3 the up direction

combos <- list(c("DE_down", "Ac_down"), c("DE_down", "me3_up"), c("DE_down", "Ac_down", "me3_up"),
               c("DE_up", "Ac_up"), c("DE_up", "me3_down"), c("DE_up", "Ac_up", "me3_down"))
pick <- function(t, g) t[t$gene %in% g, , drop = FALSE]

counts <- list()
for (cb in combos) {
  g <- Reduce(intersect, sets[cb])
  tab <- rna[rna$gene_name %in% g, ]
  # Column order: RNA columns, then Ac columns (.x), then me3 columns (.y)
  if ("Ac_up" %in% cb || "Ac_down" %in% cb) tab <- merge(tab, pick(ac, g), by.x = "gene_name", by.y = "gene", suffixes = c("", ".x"))
  if ("me3_up" %in% cb || "me3_down" %in% cb) tab <- merge(tab, pick(me, g), by.x = "gene_name", by.y = "gene", suffixes = c(".x", ".y"))
  f <- paste0(pre, "_", paste(sub("^(DE|Ac|me3)_", "\\1_", cb), collapse = "_"), ".csv")
  write.csv(tab, file.path(out, f), row.names = FALSE)
  counts[[f]] <- data.frame(file = f, genes = length(g), rows = nrow(tab))   # rows > genes means several regions per gene
}


# Step 4 · Venn counts ---------------------------------------------------------
# All RNA x Ac x me3 direction combinations (including "unexpected" ones, for comparison)

v <- list()
for (d in c("DE_up", "DE_down")) for (x in c("Ac_up", "Ac_down")) for (y in c("me3_up", "me3_down"))
  v[[length(v) + 1]] <- data.frame(RNA = d, Ac = x, me3 = y, n_RNA = length(sets[[d]]), n_Ac = length(sets[[x]]), n_me3 = length(sets[[y]]),
                                   RNA_Ac = length(intersect(sets[[d]], sets[[x]])), RNA_me3 = length(intersect(sets[[d]], sets[[y]])),
                                   all3 = length(Reduce(intersect, sets[c(d, x, y)])))
write.csv(do.call(rbind, v), file.path(out, "venn_overlap_counts.csv"), row.names = FALSE)


# Step 5 · IPA input -----------------------------------------------------------

ipa <- unique(c(intersect(c(de_up, de_dn), names(acd)), intersect(c(de_up, de_dn), names(med))))
write.csv(rna[rna$gene_name %in% ipa, ], file.path(out, "IPA_input_RNA_and_(Ac_or_me3).csv"), row.names = FALSE)

print(do.call(rbind, counts))
message("IPA input genes (RNA ∩ (Ac ∪ me3)): ", length(ipa))
