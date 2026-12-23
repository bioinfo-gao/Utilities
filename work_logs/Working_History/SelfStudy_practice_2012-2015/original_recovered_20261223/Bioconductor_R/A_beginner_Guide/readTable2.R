Squid <- read.table(file = "C:\\Dropbox\\Codes\\Bioconductor_R\\A beginner's Guide\\Rbook\\squid.txt",
header = TRUE)
Squid
names(Squid)
str(Squid)
M1=lm(GSI~ factor(Location) + factor(Year), data= Squid)
M1
Squid$GSI
Squid[,4]
mean(Squid$GSI)
attach(Squid)
GSI
boxplot(GSI)
mean(GSI)
detach(Squid)
unique(Squid$Sex)
Sel = Squid$Sex==1
SquidM= Squid[Sel,]
SquidM

SquidF= Squid[Squid$Sex==2,]
SquidF

Squid123= Squid[Squid$Location !=4,]
Squid123
ord1=order(Squid$Month)
SquidF23= Squid[Squid$Sex==2 & Squid$Location == 2 | Squid$Location ==3,]
SquidF23




