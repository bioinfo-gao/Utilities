Owls <- read.table(file="C:\\Users\\gaoz\\Dropbox\\Codes\\Bioconductor_R\\A beginner's Guide\\RBook\\Owls.txt", header = TRUE)
names(Owls)
str(Owls)
unique(Owls$Nest)

AllNests <- unique(Owls$Nest)
for (i in 1:27){
   Nest.i <- AllNests[i]
   Owls.i <- Owls[Owls$Nest == Nest.i, ]
   YourFileName <- paste(Nest.i,".jpg",sep="")
   jpeg(file=YourFileName)
   plot(x = Owls.i$ArrivalTime, y = Owls.i$NegPerChick,
     xlab = "Arrival Time", ylab = "Negotiation time",
     main =  Nest.i)
   dev.off()
}