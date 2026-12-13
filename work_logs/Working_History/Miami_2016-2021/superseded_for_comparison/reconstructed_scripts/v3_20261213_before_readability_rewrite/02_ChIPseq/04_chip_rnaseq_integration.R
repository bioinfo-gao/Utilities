#!/usr/bin/env Rscript
# RNA-seq DE x H3K27ac x H3K27me3 cross-classification, as delivered to the Briegel lab (LBH in MCF7, 2020-10).
# Evidence (e-mail thread 2020-09-25..10-21, original_recovered/10_*/d_*/2020-10_Briegel_ChIPseq_x_RNAseq_integration.txt):
#   six CSVs  MCF7_DE_{up,down}_Ac_{up,down}[ _me3_{down,up}].csv  -- expected pairing: DE up with Ac up and/or me3 down,
#   DE down with Ac down and/or me3 up; columns before "Merged.Region.x" = RNA-seq, then Ac-ChIP (.x), then me3-ChIP (.y);
#   signs read from log2FoldChange (RNA), Log2Ratio.H3K27Ac.LBH.Vector.x and Log2Ratio.H3K27me3.LBH.Vector.y;
#   9 Venn diagrams + common gene lists (2020-10-13); triple intersection too small -> IPA on RNA ∩ (Ac or me3) (2020-10-21).
# The ChIP tables came from the PI (genes in col V, fold change in col N), one row per region; no replicates.
# Reconstruction choices (NOT recorded): RNA DE = padj < 0.05; a ChIP gene is "up" if any of its regions has log2 ratio > 0
# and none < 0 (mixed-direction genes are reported separately), optional |log2 ratio| cut-off.
# Usage: Rscript 04_... <rna_DE.csv: gene_name,log2FoldChange,padj> <ac.csv: gene,log2ratio[,region]> <me3.csv: gene,log2ratio[,region]>
#        <out_dir> [prefix=MCF7] [rna_padj=0.05] [chip_min_abs_log2=0]
a <- commandArgs(TRUE)
rna <- read.csv(a[1], stringsAsFactors = FALSE); ac <- read.csv(a[2], stringsAsFactors = FALSE); me <- read.csv(a[3], stringsAsFactors = FALSE)
out <- a[4]; pre <- if (length(a) >= 5) a[5] else "MCF7"
rp <- if (length(a) >= 6) as.numeric(a[6]) else 0.05; cmin <- if (length(a) >= 7) as.numeric(a[7]) else 0
dir.create(out, showWarnings = FALSE, recursive = TRUE)
rna <- rna[!is.na(rna$padj) & rna$padj < rp & !is.na(rna$log2FoldChange), ]
de_up <- unique(rna$gene_name[rna$log2FoldChange > 0]); de_dn <- unique(rna$gene_name[rna$log2FoldChange < 0])
chip_dir <- function(t, nm) {
  t <- t[!is.na(t$log2ratio) & abs(t$log2ratio) > cmin & t$gene != "", ]
  s <- tapply(t$log2ratio, t$gene, function(v) if (all(v > 0)) "up" else if (all(v < 0)) "down" else "mixed")
  message(nm, ": ", paste(names(table(s)), table(s), sep = "=", collapse = " ")); s
}
acd <- chip_dir(ac, "H3K27ac genes"); med <- chip_dir(me, "H3K27me3 genes")
sets <- list(DE_up = de_up, DE_down = de_dn,
             Ac_up = names(acd)[acd == "up"], Ac_down = names(acd)[acd == "down"],
             me3_up = names(med)[med == "up"], me3_down = names(med)[med == "down"])
combos <- list(c("DE_down", "Ac_down"), c("DE_down", "me3_up"), c("DE_down", "Ac_down", "me3_up"),
               c("DE_up", "Ac_up"), c("DE_up", "me3_down"), c("DE_up", "Ac_up", "me3_down"))
pick <- function(t, g) t[t$gene %in% g, , drop = FALSE]
counts <- list()
for (cb in combos) {
  g <- Reduce(intersect, sets[cb])
  tab <- rna[rna$gene_name %in% g, ]
  if ("Ac_up" %in% cb || "Ac_down" %in% cb) tab <- merge(tab, pick(ac, g), by.x = "gene_name", by.y = "gene", suffixes = c("", ".x"))
  if ("me3_up" %in% cb || "me3_down" %in% cb) tab <- merge(tab, pick(me, g), by.x = "gene_name", by.y = "gene", suffixes = c(".x", ".y"))
  f <- paste0(pre, "_", paste(sub("^(DE|Ac|me3)_", "\\1_", cb), collapse = "_"), ".csv")
  write.csv(tab, file.path(out, f), row.names = FALSE)
  counts[[f]] <- data.frame(file = f, genes = length(g), rows = nrow(tab))
}
# pairwise / three-way overlap counts behind the Venn diagrams
v <- list()
for (d in c("DE_up", "DE_down")) for (x in c("Ac_up", "Ac_down")) for (y in c("me3_up", "me3_down"))
  v[[length(v) + 1]] <- data.frame(RNA = d, Ac = x, me3 = y, n_RNA = length(sets[[d]]), n_Ac = length(sets[[x]]), n_me3 = length(sets[[y]]),
                                   RNA_Ac = length(intersect(sets[[d]], sets[[x]])), RNA_me3 = length(intersect(sets[[d]], sets[[y]])),
                                   all3 = length(Reduce(intersect, sets[c(d, x, y)])))
write.csv(do.call(rbind, v), file.path(out, "venn_overlap_counts.csv"), row.names = FALSE)
ipa <- unique(c(intersect(c(de_up, de_dn), names(acd)), intersect(c(de_up, de_dn), names(med))))
write.csv(rna[rna$gene_name %in% ipa, ], file.path(out, "IPA_input_RNA_and_(Ac_or_me3).csv"), row.names = FALSE)
print(do.call(rbind, counts)); message("IPA input genes (RNA ∩ (Ac ∪ me3)): ", length(ipa))
