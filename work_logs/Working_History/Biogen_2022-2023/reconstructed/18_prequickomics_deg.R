#!/usr/bin/env Rscript
# =============================================================================
# 18_prequickomics_deg.R  --  QuickOmics 上线前自己做的 bulk RNA-seq PCA 与差异表达
# =============================================================================
#
# !! 这是 2026-12-12 的重建版，不是当年的原脚本（原脚本没有找到）。
#
# 【目标】
#   2022-02/03 对化合物处理的 iPSC、NGN2 样本：看样本分布 (PCA)，
#   再做"全部化合物合并 vs DMSO"的差异表达和 top 100 热图。
#
# 【在流程中的位置】
#   RSEM 计数表 → 【18 本脚本】          （之后这项工作改用 16 + 17）
#   单个化合物 vs DMSO 用 Miami 目录的 02_deseq2_two_group.R
#
# 【输入】
#   $1  genes.expected_count.tsv（第 1 列基因 ID，其余每样本一列）
#   $2  输出目录
#   样本名规则（脚本靠它分组）：
#     批 1  <CELL>_BIO_<化合物>_<重复>_<剂量><uM|nM>
#     批 2  <CELL>_<化合物>_<3x|10x>_<重复>      （从图上标签读出，未见过计数表列名）
#     对照  <CELL>_DMSO_<重复>
#   要剔除低质量样本：从输入表删掉对应列（批 2 做过，具体哪些没有记录）
#
# 【输出】
#   sample_info.csv                 解析出的细胞、化合物、分组
#   PCA_3D.pdf, PCA_2D.pdf          全部样本
#   PCA_2D_<cell>.pdf               每种细胞
#   Compoundsvs<cell>_DMSO.csv/.pdf 差异表达表与 top 100 热图
#
# 【步骤】
#   步骤 0  加载包
#   步骤 1  三个画图函数：PCA_3D / PCA_2D / heatmap_2group（抄自 Miami 模板）
#   步骤 2  读计数表
#   步骤 3  解析样本名，得到分组
#   步骤 4  低表达过滤 + VST，全样本 PCA
#   步骤 5  每种细胞：2D PCA → DESeq2 → 热图
#
# 【相对模板改了什么】（为了和 2022 年的图一致）
#   PCA_3D 改用 pdf 设备、显示样本名、图例放底部、20x20 in；
#   分细胞的 PCA_2D 12x8.5 in；热图 12.5x23 in（模板 x2.5）、列标签竖排；
#   另加一张全样本 PCA_2D；批 2 用 3x/10x 剂量且不固定坐标比例。
#
# 【用法】
#   Rscript 18_prequickomics_deg.R <genes.expected_count.tsv> <out_dir>
#
# 【来源】 Miami 模板 Differential_RNASeq6...rmd，以及它当时产出的图
#          (original_recovered/11_prequickomics_figures_2022/)
# =============================================================================


# 步骤 0 · 加载包 --------------------------------------------------------------

suppressPackageStartupMessages({
  library(DESeq2)         # 差异表达、VST 归一化
  library(edgeR)          # 只用 cpm() 做低表达过滤
  library(ggplot2)        # 2D PCA
  library(ggrepel)        # 不重叠的样本名标签
  library(gplots)         # heatmap.2
  library(plot3D)         # 3D PCA
  library(RColorBrewer)   # 调色板
  library(scales)         # percent()
})


# 步骤 1 · 画图函数（抄自 Miami 模板，函数体内的英文注释是原有的） -------------

# 3D PCA。 Data: 基因 x 样本矩阵；g1_level 决定颜色；g2_level 决定点形状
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

# 2D PCA (PC1 x PC2)，轴标题带方差解释比例；label=TRUE 时用 label_info 标点；
# fixed=TRUE 时两轴等比例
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

# 两组热图。默认取 p 值最小的 100 个基因；上调与下调基因分别聚类后上下拼接，
# 样本列也聚类；颜色按行标准化 (z-score)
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

# 步骤 2 · 读计数表 ------------------------------------------------------------

a <- commandArgs(TRUE)
stopifnot(length(a) == 2)
out <- a[2]
dir.create(out, showWarnings = FALSE, recursive = TRUE)

t0 <- read.delim(a[1], check.names = FALSE)
num <- vapply(t0[-1], is.numeric, TRUE)         # 丢掉非数值的注释列
raw <- round(as.matrix(t0[-1][num]))            # RSEM expected_count 是小数，DESeq2 要整数
rownames(raw) <- t0[[1]]


# 步骤 3 · 解析样本名 ----------------------------------------------------------

s <- data.frame(ID = colnames(raw))
batch2 <- !any(grepl("_BIO_", s$ID))            # 没有 "_BIO_" 就按批 2 命名处理
pat <- if (batch2) "^([^_]+)_(([0-9]+)_(3x|10x)_([0-9]+)|DMSO_([0-9]+[A-Z]?))$" else
  "^([^_]+)_(BIO_([0-9]+)_([0-9]+)_([0-9.]+)(uM|nM)|DMSO_([0-9]+))$"
m <- regmatches(s$ID, regexec(pat, s$ID))
bad <- s$ID[lengths(m) == 0]                    # 有一个名字不认识就停，不猜
if (length(bad)) stop("sample names not understood: ", paste(head(bad), collapse = ", "))

m <- do.call(rbind, m)
s$cell <- m[, 2]
s$cmpd <- ifelse(m[, 4] == "", "DMSO", m[, 4])

# 剂量档：批 2 名字里直接有；批 1 把 uM/nM 统一后，同细胞同化合物的最高剂量记 H，其余 L
if (batch2) {
  tier <- m[, 5]
} else {
  nM <- suppressWarnings(as.numeric(m[, 6])) * ifelse(m[, 7] == "uM", 1000, 1)
  top <- ave(nM, s$cell, s$cmpd, FUN = function(x) max(x))
  tier <- ifelse(nM == top, "H", "L")
}
s$group <- paste(s$cell, ifelse(s$cmpd == "DMSO", "DMSO", paste(s$cmpd, tier, sep = "_")), sep = "_")
write.csv(s, file.path(out, "sample_info.csv"), row.names = FALSE)     # 出图前先核对分组


# 步骤 4 · 过滤、VST、全样本 PCA -----------------------------------------------

keep <- rowSums(cpm(raw) > 0.5) > 2                                   # template filter：至少 3 个样本 CPM > 0.5
vsd <- assay(varianceStabilizingTransformation(DESeqDataSetFromMatrix(raw[keep, ], s, ~ 1)))   # 方差稳定化，只用于画图
PCA_3D(vsd, "PCA_3D.pdf", out, s$group, s$cell)
PCA_2D(vsd, "PCA_2D", out, s$group, label = TRUE, label_info = s$ID, fixed = !batch2, w = 12, h = 16)


# 步骤 5 · 每种细胞：PCA → DESeq2 → 热图 ---------------------------------------
# 比较是"该细胞的全部化合物样本（合并）vs 该细胞的 DMSO"

for (ce in unique(s$cell)) {
  i <- s$cell == ce
  v <- vsd[, i]

  # 批 1 的点标签去掉细胞名和 "BIO_" 前缀，图上更短
  PCA_2D(v, paste0("PCA_2D_", ce), out, s$group[i], label = TRUE, label_info = if (batch2) s$ID[i] else sub("^[^_]+_(BIO_)?", "", s$ID[i]), fixed = !batch2)

  cond <- factor(ifelse(s$cmpd[i] == "DMSO", "DMSO", "Compounds"), levels = c("DMSO", "Compounds"))   # DMSO 作基准
  stopifnot(nlevels(droplevels(cond)) == 2)
  res <- results(DESeq(DESeqDataSetFromMatrix(raw[keep, i], data.frame(cond), ~ cond)), contrast = c("cond", "Compounds", "DMSO"))
  write.csv(as.data.frame(res)[order(res$pvalue), ], file.path(out, paste0("Compoundsvs", ce, "_DMSO.csv")))

  ok <- !is.na(res$pvalue)
  heatmap_2group(v[ok, ], res$pvalue[ok], res$log2FoldChange[ok], paste0("Compoundsvs", ce, "_DMSO"), out)
  message(ce, ": ", sum(i), " samples, padj<0.05 = ", sum(res$padj < 0.05, na.rm = TRUE))
}
