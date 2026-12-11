#!/usr/bin/env Rscript
# Differential binding + annotation + overlap with RNA-seq DE genes (LBH project, Briegel lab, 2020).
# Evidence (Methods e-mail): DiffBind 1.20 for differential peaks; goldmine 1.0 for genomic annotation; ChIPQC for QC;
# "no replicates -> report log2FC only, no p-values"; deliverables: 6 DE x H3K27Ac x H3K27me3 intersection CSVs (2020-10-04),
# 9 Venn diagrams (2020-10-13), then RNA-seq ∩ (me3 OR Ac) for IPA because the triple intersection was too small (2020-10-21).
# Here: DiffBind (current API) + ChIPseeker as the annotation stand-in (goldmine is no longer on Bioconductor).
# Usage: Rscript 02_... <diffbind_samplesheet.csv> <contrast factor e.g. Condition> <rna_DE.csv with gene_name,padj,log2FoldChange> <out_dir>
suppressPackageStartupMessages({library(DiffBind); library(ChIPseeker); library(TxDb.Hsapiens.UCSC.hg38.knownGene); library(org.Hs.eg.db)})
a <- commandArgs(TRUE); ss <- a[1]; fac <- a[2]; rna <- read.csv(a[3]); out <- a[4]; dir.create(out, showWarnings = FALSE)
db <- dba(sampleSheet = ss)
db <- dba.count(db, summits = 250)
reps <- min(table(dba.show(db)[[fac]]))
if (reps >= 2) {
  db <- dba.normalize(db); db <- dba.contrast(db, categories = get(paste0("DBA_", toupper(fac))), minMembers = 2)
  db <- dba.analyze(db); rep <- dba.report(db, th = 0.05)
} else {                         # no replicates: fold change only (as stated in the 2020 Methods)
  cnt <- dba.peakset(db, bRetrieve = TRUE); m <- as.data.frame(mcols(cnt)); g <- dba.show(db)[[fac]]
  lv <- unique(g); rep <- cnt; mcols(rep) <- NULL
  rep$log2FC <- log2((rowMeans(m[, g == lv[2], drop = FALSE]) + 1) / (rowMeans(m[, g == lv[1], drop = FALSE]) + 1))
  message("no replicates -> log2FC only (", lv[2], " / ", lv[1], ")")
}
anno <- annotatePeak(rep, TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene, tssRegion = c(-1000, 0), annoDb = "org.Hs.eg.db")
ad <- as.data.frame(anno); write.csv(ad, file.path(out, "differential_peaks_annotated.csv"), row.names = FALSE)
pdf(file.path(out, "peak_annotation_pie.pdf")); plotAnnoPie(anno); dev.off()
de <- unique(rna$gene_name[!is.na(rna$padj) & rna$padj < 0.05])
ov <- intersect(de, unique(ad$SYMBOL)); write.csv(data.frame(gene = ov), file.path(out, "RNAseq_DE_and_peak_genes.csv"), row.names = FALSE)
message("DE genes: ", length(de), "; genes with differential peak: ", length(unique(ad$SYMBOL)), "; overlap: ", length(ov))
# Venn per mark pair: run this script once per mark, then intersect the *_peak_genes lists (e.g. with VennDiagram / ggVennDiagram).
