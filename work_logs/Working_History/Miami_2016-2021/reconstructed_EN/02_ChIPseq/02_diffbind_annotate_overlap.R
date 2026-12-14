#!/usr/bin/env Rscript
# =============================================================================
# 02_ChIPseq / 02  --  differential binding (DiffBind) + peak annotation + overlap with DE genes
# =============================================================================
#
# [Goal]  Briegel lab LBH project (2020): which genes change both in binding and in expression
#
# [Position in the workflow]
#   01 (BAM + peaks) → [02 this script] (run once per histone mark)
#
# [Input] positional arguments
#   $1  DiffBind sample sheet csv
#   $2  contrast factor column, e.g. Condition
#   $3  RNA differential table csv (gene_name, padj, log2FoldChange)
#   $4  output directory
#
# [Output]
#   differential_peaks_annotated.csv   peaks + genomic annotation
#   peak_annotation_pie.pdf
#   RNAseq_DE_and_peak_genes.csv       overlapping genes
#
# [Steps]
#   Step 1  read sample sheet, count on the peak set
#   Step 2  differential analysis (with / without replicates)
#   Step 3  peak annotation
#   Step 4  overlap with RNA-seq DE genes
#
# [Important rule]  If a group has no biological replicate, report log2FC only, no p value (2020 Methods).
#
# [Difference from the original]  DiffBind 1.20 + goldmine 1.0 were used then; goldmine has been removed
#   from Bioconductor, so ChIPseeker replaces it here, and DiffBind uses the current interface.
#
# [Usage]
#   Rscript 02_diffbind_annotate_overlap.R samplesheet.csv Condition rna_DE.csv out
#   After each mark is done, intersect the gene lists and draw Venn diagrams (VennDiagram etc.)
#
# [Source] Methods email; deliverables: 6 DE x H3K27Ac x H3K27me3 overlap CSVs (2020-10-04),
#          9 Venn diagrams (2020-10-13)
# =============================================================================


suppressPackageStartupMessages({
  library(DiffBind)                            # Differential binding
  library(ChIPseeker)                          # Peak annotation
  library(TxDb.Hsapiens.UCSC.hg38.knownGene)   # hg38 gene models
  library(org.Hs.eg.db)                        # Entrez → gene symbol
})


# Step 1 · Read and count ------------------------------------------------------

a <- commandArgs(TRUE)
ss <- a[1]
fac <- a[2]
rna <- read.csv(a[3])
out <- a[4]
dir.create(out, showWarnings = FALSE)

db <- dba(sampleSheet = ss)
db <- dba.count(db, summits = 250)             # Count within ±250 bp of the peak summit


# Step 2 · Differential analysis -----------------------------------------------

reps <- min(table(dba.show(db)[[fac]]))        # Number of replicates in the smallest group
if (reps >= 2) {
  db <- dba.normalize(db)
  db <- dba.contrast(db, categories = get(paste0("DBA_", toupper(fac))), minMembers = 2)
  db <- dba.analyze(db)
  rep <- dba.report(db, th = 0.05)
} else {
  # No replicates: only the log2 ratio of the two group means
  cnt <- dba.peakset(db, bRetrieve = TRUE)
  m <- as.data.frame(mcols(cnt))
  g <- dba.show(db)[[fac]]
  lv <- unique(g)                              # The first level is the denominator
  rep <- cnt
  mcols(rep) <- NULL
  rep$log2FC <- log2((rowMeans(m[, g == lv[2], drop = FALSE]) + 1) / (rowMeans(m[, g == lv[1], drop = FALSE]) + 1))
  message("no replicates -> log2FC only (", lv[2], " / ", lv[1], ")")
}


# Step 3 · Peak annotation -----------------------------------------------------

anno <- annotatePeak(rep, TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene, tssRegion = c(-1000, 0), annoDb = "org.Hs.eg.db")   # Promoter = 1 kb upstream of TSS
ad <- as.data.frame(anno)
write.csv(ad, file.path(out, "differential_peaks_annotated.csv"), row.names = FALSE)
pdf(file.path(out, "peak_annotation_pie.pdf"))
plotAnnoPie(anno)
dev.off()


# Step 4 · Overlap with RNA-seq ------------------------------------------------

de <- unique(rna$gene_name[!is.na(rna$padj) & rna$padj < 0.05])
ov <- intersect(de, unique(ad$SYMBOL))
write.csv(data.frame(gene = ov), file.path(out, "RNAseq_DE_and_peak_genes.csv"), row.names = FALSE)
message("DE genes: ", length(de), "; genes with differential peak: ", length(unique(ad$SYMBOL)), "; overlap: ", length(ov))
