Dmat <- matrix(nrow=8, ncol=4) # here the "<-" cannot be replaced with "="
Dmat[,1] = c(58,55,53,52,88,99,77,66)
Dmat[,2] = 1:8
Dmat[,3] = c(25,15,13,22,83,29,74,63)
Dmat[,4] = 16:9
colnames(Dmat) = c("Wingcrd","Tarsus","Head","Wt")
Dmat