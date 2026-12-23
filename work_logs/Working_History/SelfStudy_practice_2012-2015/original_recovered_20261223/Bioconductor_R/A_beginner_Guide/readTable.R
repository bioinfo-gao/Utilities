setwd("C:\\Dropbox\\Codes\\Bioconductor_R\\A beginner's Guide\\Rbook")
Squid <- read.table(file = "squidGSI.txt",header = TRUE)
Squid

#double backslash
Sq1<-read.table(file="C:\\Dropbox\\Codes\\BioconductorR\\A beginner's Guide\\Rbook\\squid1.txt",header=T)
#single slash
Sq2<-read.table(file="C:/Dropbox/Codes/BioconductorR/A beginner's Guide/RBook/squid2.txt",header=T)

ZMerged<-merge(Sq1,Sq2,by="Sample")
ZMerged
