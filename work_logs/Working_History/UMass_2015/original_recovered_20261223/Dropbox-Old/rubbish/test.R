library(ggplot2)
setwd("E:/Dropbox/UMMS/UChicago")
mydata<-read.csv("cycle_quality_std.txt", sep='\t', header=F)
cycle<-mydata[,1]
quality<-mydata[,2]
std<-mydata[,3]

png("quality_vs_cycle.jpg")
qplot(cycle,
      geom="histogram",
      binwidth = 0.5,  
      main = "Histogram for Quality vs cycle", 
      xlab = "cycle",  
      fill=I("blue"), 
      col=I("red"), 
      alpha=I(.2),
      xlim=c(0,151),
      ylim=c(c,45),
      )