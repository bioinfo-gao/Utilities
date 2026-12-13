#!/usr/bin/Rscript
#Author Zhen Gao (Email: zhen.gao@yahoo.com) 
#Create-Date:05-28-2015

mydata<-read.csv("cycle_quality_std.txt", sep='\t', header=TRUE)
cycle<-mydata[,1]
quality<-mydata[,2]
std<-mydata[,3]

png("quality_vs_cycle.png", width=1600, height=672, units='px') 
par(pin=c(19,7)) #to set plot-area size
barfigure<-barplot(beside     = TRUE, 
                   quality, 
                   names.arg  = cycle,
                   border     = "black",
                   col        = c("purple","green3","blue","red"),
                   width      = 5,
                   ylim       = c(0,45),
                   space      = 0.5,
                   cex.names  = 1.5,
                   cex.main   = 2.5,
                   cex.lab    = 2.0,
                   main       = "Quality for each cycle",
                   xlab       ="Cycle Number",
                   ylab       ="Phred33 Quality"
                   ) 
      
arrows(barfigure,
       quality+std,
       barfigure,
       quality-std,
       code   =3,
       lwd    = 0.5,
       angle  = 90,
       length = 0.05
      )
box()
 
