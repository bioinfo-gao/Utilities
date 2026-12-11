# open ranked list of genes
#  and sort them into GSEA input files
#setRepositories() #select 1 2 3
#install.packages("limma")
#install.packages("DBI")
#install.packages("codetools")
#install.packages("RCurl")
#install.packages("XML")
#install.packages("survival")
#install.packages("lattice")
#install.packages("locfit")
#install.packages("bumphunter")
#install.packages("multtest")
#install.packages("MASS")
#install.packages("siggenes")
#install.packages("genefilter")
#install.packages("nlme")
#install.packages("minfi", dependencies=T)
#install.packages("Matrix", dependencies=T)
#install.packages("mgcv", dependencies=T)
#install.packages("KernSmooth")
#install.packages("lumi", dependencies=T)
#install.packages("lumiHumanAll.db")
#install.packages("qvalue")
#install.packages("gplots")
#install.packages("RColorBrewer")

library(lumi)
library(limma)
library(lumiHumanAll.db)
library(lumiHumanIDMapping)
library(annotate)
library(multtest)
library(qvalue)

main_dir = "/home/jamesban/Desktop/Projects/Rai_2015"
folder1 = "11_11_2014_P_Rai"
folder2 = "Rai_07152015 repeat"
file1 = file.path(main_dir, folder1, "Karen_11072014_Sample_Probe_Profile_GS.txt")
file2 = file.path(main_dir, folder2, "Rai_07152015 repeat_Sample_Probe_Profile_GX.txt")
Date = Sys.Date()
Project = paste0("Rai_", gsub("-", "_", Date))
outfolder = file.path(main_dir, Project)
dir.create(outfolder, showWarnings = F)

all.2014<-lumiR.batch(file1,lib="lumiHumanIDMapping")

allb.2014<-lumiB(all.2014)
allt.2014<-lumiT(allb.2014, method="log2")
alln.2014<-lumiN(allt.2014)

allnq.2014<-lumiQ(alln.2014)
ndata.2014<-exprs(allnq.2014)

all.2015<-lumiR.batch(file2,lib="lumiHumanIDMapping")

allb.2015<-lumiB(all.2015)
allt.2015<-lumiT(allb.2015, method="log2")
alln.2015<-lumiN(allt.2015)

allnq.2015<-lumiQ(alln.2015)
ndata.2015<-exprs(allnq.2015)

# make a chip file 
geneLabels.2014 <- featureData(allnq.2014)
probelist.2014 <- rownames(geneLabels.2014)
geneSymbol.2014 <- getSYMBOL(probelist.2014,"lumiHumanAll.db")

geneLabels.2015 <- featureData(allnq.2015)
probelist.2015 <- rownames(geneLabels.2015)
geneSymbol.2015 <- getSYMBOL(probelist.2015,"lumiHumanAll.db")

#probe2symb <- cbind(as.character(geneLabels$ProbeID), geneSymbol, geneSymbol)
#colnames(probe2symb) = c("Probe Set ID", "Gene Symbol", "Gene Title")
#write.table(probe2symb,"HumanHT12_V4_0_R1_15002873_B.chip",row.names=F,
#	sep="\t",quote=F)


## limma for SB0 FBS vs CSS
limma_contrast = function(dataset,contrast1,contrast2, outfilename, SYMBOL){
	outfile = file.path(outfolder, paste0(outfilename, ".csv"))
	c1 = grep(contrast1, colnames(dataset))
	c2 = grep(contrast2, colnames(dataset))
	C1<- dataset[, c(c1,c2)]
	Design<-data.frame(cbind(CC1=c(rep(1,length(c1)),rep(0,length(c2))), 
		CC2=c(rep(0,length(c1)),rep(1,length(c2)))))
	fit<-lmFit(C1,Design)
	cont.matrix<-makeContrasts(cc=CC1-CC2,levels=Design)
	fit2 <- contrasts.fit(fit,cont.matrix)
	fit2<-eBayes(fit2)
	aa<-fit2$p.value
	t.stat = fit2$t

	a1<-aa[,1]
	bh<-mt.rawp2adjp(a1, "BH")
	adjustedP<-bh$adjp[order(bh$index),]
	foldchange<-2^fit2$coef
	result1<-cbind(a1, fit2$coef,foldchange, t.stat, adjustedP,SYMBOL)
	result1<-result1[,-1]
	colnames(result1)[1:6]<-c("coef", "foldchange", "stat", "rawp","FDR","geneSymbol")
	write.csv(result1, outfile)
}

limma_contrast(ndata.2015, "SB0_FBS", "SB0_CSS", "SB0_FBSvsSB0_CSS_2015", geneSymbol.2015)
limma_contrast(ndata.2015, "SB5_CSS", "SB0_CSS", "SB5_CSSvsSB0_CSS_2015", geneSymbol.2015)
limma_contrast(ndata.2015, "SB5_FBS", "SB0_FBS", "SB5_FBSvsSB0_FBS_2015", geneSymbol.2015)
limma_contrast(ndata.2015, "SB5_FBS", "SB5_CSS", "SB5_FBSvsSB5_CSS_2015", geneSymbol.2015)

limma_contrast(ndata.2014, "SB0_FBS", "SB0_CSS", "SB0_FBSvsSB0_CSS_2014",geneSymbol.2014)
limma_contrast(ndata.2014, "SB5_CSS", "SB0_CSS", "SB5_CSSvsSB0_CSS_2014",geneSymbol.2014)
limma_contrast(ndata.2014, "SB5_FBS", "SB0_FBS", "SB5_FBSvsSB0_FBS_2014",geneSymbol.2014)
limma_contrast(ndata.2014, "SB5_FBS", "SB5_CSS", "SB5_FBSvsSB5_CSS_2014",geneSymbol.2014)

#limma_contrast(ndata.2015, "SB0_CSS", "SB0_FBS", "SB0_CSSvsSB0_FBS_2015", geneSymbol.2015)


##################
# read list and output .rnk file for GSEA analysis
geneTable.2014 <- cbind(X=rownames(geneLabels.2014),ProbeID=geneLabels.2014$ProbeID)
geneTable.2015 <- cbind(X=rownames(geneLabels.2015),ProbeID=geneLabels.2015$ProbeID)

SB0_FBSvsSB0_CSS_2014 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB0_FBSvsSB0_CSS_2014.csv"))
SB5_CSSvsSB0_CSS_2014 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_CSSvsSB0_CSS_2014.csv"))
SB5_FBSvsSB0_FBS_2014 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_FBSvsSB0_FBS_2014.csv"))
SB5_FBSvsSB5_CSS_2014 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_FBSvsSB5_CSS_2014.csv"))

SB0_FBSvsSB0_CSS_2015 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB0_FBSvsSB0_CSS_2015.csv"))
SB5_FBSvsSB0_FBS_2015 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_FBSvsSB0_FBS_2015.csv"))
SB5_FBSvsSB5_CSS_2015 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_FBSvsSB5_CSS_2015.csv"))
SB5_CSSvsSB0_CSS_2015 <- read.csv(file.path("/home/jamesban/Desktop/Projects/Rai_2015/Rai_2018_06_06","SB5_CSSvsSB0_CSS_2015.csv"))

#SB0_CSSvsSB0_FBS_2015 <- read.csv(file.path(main_dir, "James11_10_2015/SB0_CSSvsSB0_FBS_2015.csv"))
#SB5_FBSvsSB0_FBS_2015 <- read.csv(file.path(main_dir, "James11_10_2015/SB5_FBSvsSB0_FBS_2015.csv"))

# generate a list of genes with 
get_DE_genelist = function(DE_dataset, out_dir, pCut=0.05, FC_cut=2){
  tmp.selectSymbol = unique(DE_dataset$geneSymbol[which((DE_dataset$foldchange>FC_cut)&(DE_dataset$rawp<pCut))])
  write.table(tmp.selectSymbol, file = paste0(out_dir,"/", substitute(DE_dataset), ".upreg.genelist.csv"), row.names=F, col.names = F)
  tmp.selectSymbol = unique(DE_dataset$geneSymbol[which((DE_dataset$foldchange<(1/FC_cut))&(DE_dataset$rawp<pCut))])
  write.table(tmp.selectSymbol, file = paste0(out_dir,"/", substitute(DE_dataset), ".dnreg.genelist.csv"), row.names=F, col.names = F)
}
get_DE_genelist(SB0_FBSvsSB0_CSS_2015, paste0(outfolder, "/05242016/"), pCut = 0.05, FC_cut=2)
get_DE_genelist(SB5_CSSvsSB0_CSS_2015, paste0(outfolder, "/05242016/"), pCut = 0.05, FC_cut=2)
get_DE_genelist(SB5_FBSvsSB0_FBS_2015, paste0(outfolder, "/05242016/"), pCut = 0.05, FC_cut=2)
get_DE_genelist(SB5_FBSvsSB5_CSS_2015, paste0(outfolder, "/05242016/"), pCut = 0.05, FC_cut=2)

# use probe id as feature, merge by "X" , the first column
rnk_nuid2pid <- function(FCdata, geneTable, contrast_name){
	Temp.merge <- merge(FCdata, geneTable, by="X",all.x=T)
	#print(head(Temp.merge[, c(3,2)]))
	write.table(Temp.merge[, c(4,2)], file.path(outfolder, paste0(contrast_name, ".rnk")),row.names=F,col.names=F,
		sep="\t",quote=F)
}
rnk_nuid = function(FCdata, contrast_name){
  write.table(FCdata[, c(1,4)], file.path(outfolder, paste0(contrast_name, ".rnk")),row.names=F,col.names=F,
              sep="\t",quote=F)
}
#---use nuid---#
rnk_nuid(	SB0_FBSvsSB0_CSS_2014, "SB0_FBSvsSB0_CSS_2014")
rnk_nuid(SB5_CSSvsSB0_CSS_2014, "SB5_CSSvsSB0_CSS_2014")
rnk_nuid(SB5_FBSvsSB0_FBS_2014, "SB5_FBSvsSB0_FBS_2014")
rnk_nuid(	SB5_FBSvsSB5_CSS_2014, "SB5_FBSvsSB5_CSS_2014")

rnk_nuid(	SB0_FBSvsSB0_CSS_2015, "SB0_FBSvsSB0_CSS_2015")
rnk_nuid(SB5_CSSvsSB0_CSS_2015, "SB5_CSSvsSB0_CSS_2015")
rnk_nuid(SB5_FBSvsSB0_FBS_2015, "SB5_FBSvsSB0_FBS_2015")
rnk_nuid(	SB5_FBSvsSB5_CSS_2015, "SB5_FBSvsSB5_CSS_2015")

#---use probe id---#
rnk_nuid2pid(	SB0_FBSvsSB0_CSS_2014[,c(1,3)], geneTable.2014, "SB0_FBSvsSB0_CSS_2014")
rnk_nuid2pid(SB5_CSSvsSB0_CSS_2014[,c(1,3)], geneTable.2014, "SB5_CSSvsSB0_CSS_2014")
rnk_nuid2pid(SB5_FBSvsSB0_FBS_2014[,c(1,3)], geneTable.2014, "SB5_FBSvsSB0_FBS_2014")
rnk_nuid2pid(	SB5_FBSvsSB5_CSS_2014[,c(1,3)], geneTable.2014, "SB5_FBSvsSB5_CSS_2014")

rnk_nuid2pid(	SB0_FBSvsSB0_CSS_2015[,c(1,3)], geneTable.2015, "SB0_FBSvsSB0_CSS_2015")
rnk_nuid2pid(SB5_CSSvsSB0_CSS_2015[,c(1,3)], geneTable.2015, "SB5_CSSvsSB0_CSS_2015")
rnk_nuid2pid(SB5_FBSvsSB0_FBS_2015[,c(1,3)], geneTable.2015, "SB5_FBSvsSB0_FBS_2015")
rnk_nuid2pid(	SB5_FBSvsSB5_CSS_2015[,c(1,3)], geneTable.2015, "SB5_FBSvsSB5_CSS_2015")
#format to DE table for GO enrichment analysis
require(plyr)
SB0_CSSvsSB0_FBS_2015_nf[which(SB0_CSSvsSB0_FBS_2015_nf$geneSymbol=="GUCY1A3"),]

SB0_CSSvsSB0_FBS_2015_nf = ddply(SB0_CSSvsSB0_FBS_2015, .(geneSymbol), function(h){
  w.1 = which.min(h$rawp)
  FC = h$foldchange[w.1]
  rawp = h$rawp[w.1]
  FDR = h$FDR[w.1]
  data.frame(gene_id = h$geneSymbol[w.1], log2FoldChange = log2(FC), Raw.P.value = rawp, Adjusted.P.value = FDR)
})
SB5_CSSvsSB0_CSS_2015_nf = ddply(SB5_CSSvsSB0_CSS_2015, .(geneSymbol), function(h){
  w.1 = which.min(h$rawp)
  FC = h$foldchange[w.1]
  rawp = h$rawp[w.1]
  FDR = h$FDR[w.1]
  data.frame(gene_id = h$geneSymbol[w.1], log2FoldChange = log2(FC), Raw.P.value = rawp, Adjusted.P.value = FDR)
})
write.csv(SB0_CSSvsSB0_FBS_2015_nf, file.path(outfolder, "SB0_CSSvsSB0_FBS_2015_nf.csv"), row.names = F)
write.csv(SB5_CSSvsSB0_CSS_2015_nf, file.path(outfolder, "SB5_CSSvsSB0_CSS_2015_nf.csv"), row.names = F)

SB5_FBSvsSB0_FBS_2015_nf = ddply(SB5_FBSvsSB0_FBS_2015, .(geneSymbol), function(h){
  w.1 = which.min(h$rawp)
  FC = h$foldchange[w.1]
  rawp = h$rawp[w.1]
  FDR = h$FDR[w.1]
  data.frame(gene_id = h$geneSymbol[w.1], log2FoldChange = log2(FC), Raw.P.value = rawp, Adjusted.P.value = FDR)
})
write.csv(SB5_FBSvsSB0_FBS_2015_nf, file.path(outfolder, "SB5_FBSvsSB0_FBS_2015_nf.csv"), row.names = F)

# check only  pathway REACTOME_NITRIC_OXIDE_STIMULATES_GUANYLATE_CYCLASE	
c2cp = read.table("/home/jamesban/Desktop/Projects/GSEA/c2.cp.v5.1.symbols.gmt", sep=",", header = F, quote = "")
w.1 = grep("REACTOME_NITRIC_OXIDE_STIMULATES_GUANYLATE_CYCLASE", c2cp[,1])
guanylate = unlist(strsplit(c2cp[w.1,1], split = "\t"))
w.2 = which(SB0_CSSvsSB0_FBS_2015_nf$gene_id %in% guanylate[3:length(guanylate)])
SB0_CSSvsSB0_FBS_2015_nf[w.2,]$Raw.P.value<0.05

# making heatmap
## for 50 genes with smallest FDR
library(gplots)
library(RColorBrewer)

heatplot_toprank = function(expr_data, contrast1,contrast2, rank_data_name, by, N, decrease = F){
  Data = data.frame(get(rank_data_name))
  order.id = order(as.numeric(as.character(Data[ ,by])), decreasing = decrease)[1:N]
  Data.sort = Data[order.id, ]
  outfile = paste(outfolder, rank_data_name, ".pdf", sep="")
  c1 = grep(contrast1, colnames(expr_data))
  c2 = grep(contrast2, colnames(expr_data))
  C1 = expr_data[order.id, c(c1,c2)]
  rownames(C1) = ifelse(is.na(Data.sort$geneSymbol), rownames(C1), as.character(Data.sort$geneSymbol))
  pdf(file=outfile, width=10, height=12)
  hmcol<-rev(colorRampPalette(brewer.pal(10, "RdBu"))(256))
  heatmap.2(C1, col=hmcol, Colv=1:length(C1), scale="row",key=TRUE, keysize=0.55, symkey=FALSE,density.info="none", trace="none",cexCol=1,margins=c(8,12))
  dev.off()
}

heatplot_toprank(ndata.2014, "SB0_FBS", "SB0_CSS", "SB0_FBSvsSB0_CSS_2014", "FDR", 50)
heatplot_toprank(ndata.2014, "SB5_CSS", "SB0_CSS", "SB5_CSSvsSB0_CSS_2014", "FDR", 50)
heatplot_toprank(ndata.2014, "SB5_FBS", "SB0_FBS", "SB5_FBSvsSB0_FBS_2014", "FDR", 50)
heatplot_toprank(ndata.2014, "SB5_FBS", "SB5_CSS", "SB5_FBSvsSB5_CSS_2014", "FDR", 50)

heatplot_toprank(ndata.2015, "SB0_FBS", "SB0_CSS", "SB0_FBSvsSB0_CSS_2015", "FDR", 50)
heatplot_toprank(ndata.2015, "SB5_CSS", "SB0_CSS", "SB5_CSSvsSB0_CSS_2015", "FDR", 50)
heatplot_toprank(ndata.2015, "SB5_FBS", "SB0_FBS", "SB5_FBSvsSB0_FBS_2015", "FDR", 50)
heatplot_toprank(ndata.2015, "SB5_FBS", "SB5_CSS", "SB5_FBSvsSB5_CSS_2015", "FDR", 50)


## for 100 most variable genes
heatplot_toprank_by_sd = function(expr_data_name, unid2symbol, N, decrease = T){
  Data = get(expr_data_name)
  Data.sd = apply(Data, 1, sd)
  order.id = order(Data.sd, decreasing = decrease)[1:N]
  Data.sort = Data[order.id, ]
  Symbol.sort = unid2symbol[order.id]
  outfile = paste(outfolder, expr_data_name, ".pdf", sep="")
  rownames(Data.sort) = as.character(ifelse(is.na(Symbol.sort), rownames(Data.sort), as.character(Symbol.sort)))
  pdf(file=outfile, width=10, height=12)
  hmcol<-rev(colorRampPalette(brewer.pal(10, "RdBu"))(256))
  heatmap.2(Data.sort, col=hmcol, scale="row",key=TRUE, keysize=0.55, symkey=FALSE,density.info="none", trace="none",cexCol=1,margins=c(8,12))
  dev.off()
}
heatplot_toprank_by_sd("ndata.2014", geneSymbol.2014, 100)
heatplot_toprank_by_sd("ndata.2015", geneSymbol.2015, 100)
