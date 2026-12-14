#!/usr/bin/env Rscript
# =============================================================================
# 18_prequickomics_deg.R  --  in-house bulk RNA-seq PCA and differential expression before QuickOmics went live
# =============================================================================
#
# !! This is a reconstruction dated 2026-12-12, not the original script (the original was not found).
#
# [Goal]
#   2022-02/03, compound-treated iPSC and NGN2 samples: look at sample distribution (PCA),
#   then differential expression of "all compounds pooled vs DMSO" and a top-100 heatmap.
#
# [Position in the workflow]
#   RSEM count table → [18 this script]          (later this work moved to 16 + 17)
#   For single compound vs DMSO use 02_deseq2_two_group.R in the Miami folder
#
# [Input]
#   $1  genes.expected_count.tsv (column 1 gene ID, one column per sample)
#   $2  output directory
#   Sample naming rules (the script groups samples by them):
#     Batch 1  <CELL>_BIO_<compound>_<replicate>_<dose><uM|nM>
#     Batch 2  <CELL>_<compound>_<3x|10x>_<replicate>      (read from figure labels; count table column names never seen)
#     Control  <CELL>_DMSO_<replicate>
#   To remove low-quality samples: delete their columns from the input (done for batch 2; which ones was not recorded)
#
# [Output]
#   sample_info.csv                 parsed cell, compound, group
#   PCA_3D.pdf, PCA_2D.pdf          all samples
#   PCA_2D_<cell>.pdf               per cell type
#   Compoundsvs<cell>_DMSO.csv/.pdf differential expression table and top-100 heatmap
#
# [Steps]
#   Step 0  load packages
#   Step 1  three plotting functions: PCA_3D / PCA_2D / heatmap_2group (copied from the Miami template)
#   Step 2  read count table
#   Step 3  parse sample names into groups
#   Step 4  low-expression filter + VST, PCA of all samples
#   Step 5  per cell type: 2D PCA → DESeq2 → heatmap
#
# [Changes from the template]  (to match the 2022 figures)
#   PCA_3D uses the pdf device, shows sample names, legend at bottom, 20x20 in;
#   per-cell PCA_2D 12x8.5 in; heatmap 12.5x23 in (template x2.5), vertical column labels;
#   an extra all-sample PCA_2D; batch 2 uses 3x/10x doses and no fixed aspect ratio.
#
# [Usage]
#   Rscript 18_prequickomics_deg.R <genes.expected_count.tsv> <out_dir>
#
# [Source] Miami template Differential_RNASeq6...rmd and the figures it produced then
#          (original_recovered/11_prequickomics_figures_2022/)
# =============================================================================


# Step 0 · Load packages -------------------------------------------------------

suppressPackageStartupMessages({
  library(DESeq2)         # Differential expression, VST normalization
  library(edgeR)          # Only cpm() is used, for low-expression filtering
  library(ggplot2)        # 2D PCA
  library(ggrepel)        # Non-overlapping sample labels
  library(gplots)         # heatmap.2
  library(plot3D)         # 3D PCA
  library(RColorBrewer)   # Color palette
  library(scales)         # percent()
})


# Step 1 · Plotting functions (copied from the Miami template; English comments inside are original) -------------

# 3D PCA. Data: gene x sample matrix; g1_level sets color; g2_level sets point shape
PCA_3D = function(Data, output_pca, out_dir, g1_level = NULL, g2_level = NULL, legend.add=F){
    #clean data column name
    colnames(Data) = gsub("STAR_", "", colnames(Data))
    colnames(Data) = gsub(".count", "", colnames(Data))
    colnames(Data) = gsub("_R1", "", colnames(Data))
    
    hmcol<-rev(colorRampPalette(brewer.pal(9, "Set1"))(256))
    pch = 16
    if(is.null(g1_level)){
        type_level = pch
        col_level = "black"
    }else{
        TEMP = factor(g1_level)
        uniq_label_1 =  levels(TEMP)
        levels(TEMP) = hmcol[ceiling(seq(length.out=length(levels(TEMP)),from=1,to=256))]
        col_level = as.character(TEMP)
        uniq_col = levels(TEMP)
        if(!is.null(g2_level)){
            TEMP = factor(g2_level)
            uniq_label_2 =  levels(TEMP)
            levels(TEMP) = as.character(c(19,17,15,18,3,4,7,8,9,10)[1:length(levels(TEMP))])
            type_level = as.numeric(as.character(TEMP))
            uniq_type = as.numeric(levels(TEMP))
        }else{
            type_level = pch
        }
    }
    
    #png(file=paste0(out_dir,"/",output_pca), width=2000, height=2000, res = 300)
    fig.w = 7
    fig.h = 7
    pdf(file.path(out_dir, output_pca), width=20, height=20)   # changed: Rscript has no screen device to copy from
    par(mar=c(14, 4.1, 1.5, 3.1), xpd=TRUE)
    par(oma=c(0,0,0,0))
    Data.pca = prcomp(t(Data), center = T, scale.=F)
    with(data.frame(Data.pca$x), scatter3D(PC1, PC2, PC3, colvar = NULL, 
                                           type="h", lty.hplot=2, cex=1,
                                           ticktype = "detailed", nticks = 2,
                                           bty = "b2", #bty="b2", 
                                           xlab="PC 1",	ylab="PC 2",zlab="PC 3", 
                                           theta = -50, phi = 40, 
                                           pch=type_level,
                                           col=col_level,
                                           main = "Principal component analysis")
    )
    if(!is.null(g1_level)){
        legend("bottom", legend = uniq_label_1, pch=pch, ncol=3, 
               col = uniq_col, bty= "n", inset=c(0,-0.25), cex=0.5)
    }
    if(!is.null(g2_level)){
        legend("bottomright", legend = uniq_label_2, pch=uniq_type, 
               col = "grey", bty= "n", inset=c(0.2,-0.1), xjust=0,
               cex=0.8)
    }
    if(!legend.add){
        sample_label = colnames(Data)
    }else{
        sample_label = 1:ncol(Data)
    }
    with(data.frame(Data.pca$x), text3D(x=PC1, y=PC2, 
                                        z=PC3, labels = sample_label, col = "black", add=TRUE, colkey = FALSE, adj=1.7, cex=0.5) #sample_label ============== remove label
    )
    if(legend.add){
        legend("bottom", legend = paste0(1:ncol(Data), ": ", colnames(Data)), pch=0, yjust = 0, 
               col = "white", cex=0.3, bty= "n", ncol = 2, inset=c(-0.1,-0.2))
        fig.h = 10
    }
    dev.off()
}

# 2D PCA (PC1 x PC2), axis titles with variance explained; label=TRUE labels points with label_info;
# fixed=TRUE gives equal axis scales
PCA_2D = function(Data, output_pca, out_dir, g_level, g2_level=NULL, clustering = NULL, label = FALSE,  label_info = NA, X_lim = NULL, Y_lim = NULL, g_lab = "", g2_lab = NA, fixed = TRUE, w = 12, h = 8.5){
    
    tmp.pca = prcomp(t(Data), center = T, scale.=F)
    # tmp_pca_data_frame = as.data.frame(tmp.pca$x)  
    # tmp_pca_data_frame$ID = row.names(tmp_pca_data_frame)  
    # selected_YBZhang.Stype = YBZhang.Stype[, c("ID", "SampleID")] 
    # output_PCA = left_join(selected_YBZhang.Stype, tmp_pca_data_frame, by = "ID")       ################ added 12-12-2018 merge may have order changes  #from dplyr
    # write.csv(output_PCA[, c(1:4)], paste0(Out_dir, output_pca, ".csv"))
    
    Tmp_1 = summary(tmp.pca)
    var.pc1 = percent(Tmp_1$importance[2, "PC1"])
    var.pc2 = percent(Tmp_1$importance[2, "PC2"])
    
    TEMP = factor(as.character(g_level))
    uniq_label =  levels(TEMP)
    levels(TEMP) = rev(colorRampPalette(brewer.pal(9, "Set1"))(256))[ceiling(seq(length.out=length(uniq_label),from=1,to=256))]
    
    TEMP.PCA = data.frame(tmp.pca$x, T_level = factor(g_level))

    if(label){ 
    Temp.plot = ggplot(data = TEMP.PCA, aes(x = PC1, y = PC2, label = label_info))+  # HERE THE LABEL IS NECESSARY FOR ggrepel by ZG
            geom_text_repel( size=1.5) # point.padding = NA, segment.size = 0.2, size=1.5
    } else {
        Temp.plot = ggplot(data = TEMP.PCA, aes(x = PC1, y = PC2))
    }

    GG = Temp.plot + 
        (if (fixed) coord_fixed()) +  
        scale_color_manual(name= g_lab,values = levels(TEMP)) + 
        theme(panel.background = element_blank(),
              panel.grid.major = element_blank(), panel.grid.minor = element_blank(), 
              panel.border = element_rect(colour = "grey", fill=NA, size=1), 
              legend.position = "right", legend.direction = "vertical", legend.key = element_blank()) +
        xlab(paste0("Principal component 1 (", var.pc1, ")")) + 
        ylab(paste0("Principal component 2 (", var.pc2, ")")) 
    
    if(!is.null(g2_level)){
        TEMP2 = factor(g2_level)
        levels(TEMP2) = as.numeric(c(19,17,15,18,3,4,7,8,9,10)[1:length(levels(TEMP2))])
        GG = GG + geom_point(aes(colour = T_level, shape = g2_level)) + scale_shape_manual(name=g2_lab, values = as.numeric(levels(TEMP2)))
    }else{
        GG = GG + geom_point(aes(colour = T_level))
    }
    # if(label){
    #     GG = GG + geom_text(aes(label=label), size=1.5, hjust = -0.2, nudge_x = 1)   
    # }
    if(!is.null(clustering)){
        GG = GG + stat_ellipse(aes(group = Cluster), color="black", linetype = 2, type = "t")
    }
    if(!is.null(X_lim)){
        GG = GG + coord_cartesian(xlim = X_lim)
    }
    
    output_pca = paste0(output_pca, ".pdf")   ### added 
    ggsave(file.path(out_dir, output_pca),
           GG,
           device = "pdf",
           width = w,
           height = h)
}

# Two-group heatmap. By default the 100 genes with smallest p; up and down genes are clustered separately and stacked,
# sample columns are clustered too; colors are row z-scores
heatmap_2group = function(Data, Pvalue, log2FC, output_heatmap, out_dir, cutoffs = NULL, 
                          padj_thrshd = NULL, high_id = NULL, low_id = NULL, dist_fun = "euclidean",
                          gene_order_by = c("cluster", "fc", "none"),
                          col_range=c("redblue", "redgreen"), main=NULL, return_matrix=F){
    require(gplots)
    col_range = col_range[1]
    if(col_range == "redgreen"){
        hmcol<-rev(redgreen(50))[-seq(35, 35)] 
    }else if(col_range == "redblue"){
        hmcol<-rev(redblue(50))[-seq(35, 35)]
    }
    message("If use cutoffs, the format is cutoffs=c(pval_cutoff, FC_cutoff)\n
            If use high and low, specify the ids of columns\n")
    #hmcol<-rev(colorRampPalette(brewer.pal(10, "RdYlGn"))(256))
    #hmcol<-rev(colorRampPalette(brewer.pal(10, "RdBu"))(256))
    if(is.null(high_id)&is.null(low_id)){
        Data = Data
        heatmap_colorder = 1:ncol(Data)
    }else{
        Data = Data[, c(high_id, low_id)]
        heatmap_colorder = 1:ncol(Data)
    }
    if(!is.null(padj_thrshd)){
        DE.sort = which(Pvalue < padj_thrshd)
        title_lab = paste0("Features with significant DE for ", output_heatmap, " (adj.p < ",  padj_thrshd ,")")
    }else if(is.null(cutoffs)){
        DE.sort = order(Pvalue)[1:100]
        title_lab = paste0("Top 100 most DE features\n(", output_heatmap, ")")
    }else{
        DE.sort = which((Pvalue < cutoffs[1])&(abs(log2FC) > cutoffs[2]))
        title_lab = paste0("Features with significant DE\n(", output_heatmap, ")")
    }
    if(!is.null(main)){
        title_lab = main
    }
    if(length(DE.sort)<=100){
        labelrow = NULL
    }else{
        labelrow = NA
    }
    TEMP.data = data.frame(Data[DE.sort,])
    TEMP.up = TEMP.data[log2FC[DE.sort]>=0,]
    TEMP.dn = TEMP.data[log2FC[DE.sort]<0,]
    gene_order_by = gene_order_by[1]
    
    if(gene_order_by=="cluster"){ # default
        if(nrow(TEMP.up)>2){
            Data.up.hc = hclust(dist(TEMP.up), method="complete")  
            rowInd.up <- order.dendrogram(as.dendrogram(Data.up.hc))
            Temp1 = TEMP.data[log2FC[DE.sort]>=0,][rowInd.up,]
        }else{
            Temp1 = TEMP.data[log2FC[DE.sort]>=0,]
        }
        if(nrow(TEMP.dn)>2){
            Data.dn.hc = hclust(dist(TEMP.dn), method="complete")
            rowInd.dn <- order.dendrogram(as.dendrogram(Data.dn.hc))    
            Temp2 = TEMP.data[log2FC[DE.sort]<0,][rowInd.dn,]
        }else{
            Temp2 = TEMP.data[log2FC[DE.sort]<0,]
        }
        Temp = rbind(Temp1, Temp2)
    }else if(gene_order_by=="fc"){
        o.1 = order(log2FC[DE.sort], decreasing = T)
        Temp = TEMP.data[o.1,]
    }else if(gene_order_by=="none"){
        Temp = data.frame(Data)
    }
    
    Data.sorted = as.matrix(Temp)
    
    #Data.sorted = t(apply(Data.sorted, 1, scale)) # add scaling by row for clustering????????
    
    rownames(Data.sorted) = rownames(Temp)
    colnames(Data.sorted) = colnames(Data)
    
    #write.table(data.frame(rownames(Data.sorted)), file = paste0(out_dir,"/",output_heatmap,".genelist.csv"), row.names=F, col.names = F, quote=F)
    if(nrow(Data.sorted)>1){
        pdf(file=paste0(out_dir,"/",output_heatmap,".pdf"), width=5000/400, height=ceiling(9000/400*(0.66+nrow(Data.sorted)/300)))
        par(cex.main=0.5)
        heatmap.2(Data.sorted, hclustfun = function(h)hclust(h, method="complete"), col=hmcol, 
                  distfun = function(d)dist(d, method=dist_fun), 
                  Colv = heatmap_colorder, 
                  reorderfun = function(d, w)reorder(d, w, mean),
                  Rowv = F, dendrogram = "column", srtCol = 90, labRow = labelrow, cexRow = 0.5,
                  scale="row",key=TRUE, keysize=0.5, symkey=FALSE,density.info="none", trace="none",cexCol=0.6,
                  margins=c(9,6), lwid = c(1,4), lhei = c(0.9,5.8), key.par=list(mar=c(4, 1, 2, 0)),
                  main = title_lab) #
        dev.off()
    }
    
    if(return_matrix){
        if(return_matrix){
            Data.sorted
        }
    }
}

# Step 2 · Read count table ----------------------------------------------------

a <- commandArgs(TRUE)
stopifnot(length(a) == 2)
out <- a[2]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

t0 <- read.delim(a[1], check.names = FALSE)
num <- vapply(t0[-1], is.numeric, TRUE)         # Drop non-numeric annotation columns
raw <- round(as.matrix(t0[-1][num]))            # RSEM expected_count is fractional; DESeq2 needs integers
rownames(raw) <- t0[[1]]


# Step 3 · Parse sample names --------------------------------------------------

s <- data.frame(ID = colnames(raw))
batch2 <- !any(grepl("_BIO_", s$ID))            # Names without "_BIO_" are treated as batch 2 naming
pat <- if (batch2) "^([^_]+)_(([0-9]+)_(3x|10x)_([0-9]+)|DMSO_([0-9]+[A-Z]?))$" else
  "^([^_]+)_(BIO_([0-9]+)_([0-9]+)_([0-9.]+)(uM|nM)|DMSO_([0-9]+))$"
m <- regmatches(s$ID, regexec(pat, s$ID))
bad <- s$ID[lengths(m) == 0]                    # Stop on any unrecognized name; do not guess
if (length(bad)) stop("sample names not understood: ", paste(head(bad), collapse = ", "))

m <- do.call(rbind, m)
s$cell <- m[, 2]
s$cmpd <- ifelse(m[, 4] == "", "DMSO", m[, 4])

# Dose level: given in batch 2 names; for batch 1, unify uM/nM, the highest dose per cell and compound is H, others L
if (batch2) {
  tier <- m[, 5]
} else {
  nM <- suppressWarnings(as.numeric(m[, 6])) * ifelse(m[, 7] == "uM", 1000, 1)
  top <- ave(nM, s$cell, s$cmpd, FUN = function(x) max(x))
  tier <- ifelse(nM == top, "H", "L")
}
s$group <- paste(s$cell, ifelse(s$cmpd == "DMSO", "DMSO", paste(s$cmpd, tier, sep = "_")), sep = "_")
write.csv(s, file.path(out, "sample_info.csv"), row.names = FALSE)     # Check the grouping before plotting


# Step 4 · Filter, VST, all-sample PCA -----------------------------------------

keep <- rowSums(cpm(raw) > 0.5) > 2                                   # template filter: CPM > 0.5 in at least 3 samples
vsd <- assay(varianceStabilizingTransformation(DESeqDataSetFromMatrix(raw[keep, ], s, ~ 1)))   # Variance stabilization, for plotting only
PCA_3D(vsd, "PCA_3D.pdf", out, s$group, s$cell)
PCA_2D(vsd, "PCA_2D", out, s$group, label = TRUE, label_info = s$ID, fixed = !batch2, w = 12, h = 16)


# Step 5 · Per cell type: PCA → DESeq2 → heatmap -------------------------------
# The comparison is "all compound samples of this cell (pooled) vs DMSO of this cell"

for (ce in unique(s$cell)) {
  i <- s$cell == ce
  v <- vsd[, i]

  # Remove cell name and "BIO_" prefix from batch-1 point labels to shorten them
  PCA_2D(v, paste0("PCA_2D_", ce), out, s$group[i], label = TRUE, label_info = if (batch2) s$ID[i] else sub("^[^_]+_(BIO_)?", "", s$ID[i]), fixed = !batch2)

  cond <- factor(ifelse(s$cmpd[i] == "DMSO", "DMSO", "Compounds"), levels = c("DMSO", "Compounds"))   # DMSO as the reference
  stopifnot(nlevels(droplevels(cond)) == 2)
  res <- results(DESeq(DESeqDataSetFromMatrix(raw[keep, i], data.frame(cond), ~ cond)), contrast = c("cond", "Compounds", "DMSO"))
  write.csv(as.data.frame(res)[order(res$pvalue), ], file.path(out, paste0("Compoundsvs", ce, "_DMSO.csv")))

  ok <- !is.na(res$pvalue)
  heatmap_2group(v[ok, ], res$pvalue[ok], res$log2FoldChange[ok], paste0("Compoundsvs", ce, "_DMSO"), out)
  message(ce, ": ", sum(i), " samples, padj<0.05 = ", sum(res$padj < 0.05, na.rm = TRUE))
}
