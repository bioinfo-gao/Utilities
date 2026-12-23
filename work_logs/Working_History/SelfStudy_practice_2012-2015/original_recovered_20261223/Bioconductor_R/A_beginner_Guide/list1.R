Wingcrd = c(58,55,53,52,88,99,77,66)
Tarsus = c("East","West","South","North")
Head = 17+15i
Wt <- matrix(nrow =2, ncol=2)
Wt[,1] = c(1,2)
Wt[,2] = c(3,4)
list1 = list(WC=Wingcrd,TS=Tarsus,HD=Head,W=Wt)
list1
list1[1]
list1[3]
list1$W
list1$TS[3]
list1$W[2][1]