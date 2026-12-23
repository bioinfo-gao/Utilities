mydata<-read.table("cycle_quality_std.txt")
cycle<-mydata[,1]
quality<-mydata[,2]
std<-mydata[,3]
plot(cycle,quality)

