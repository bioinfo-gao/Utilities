A <- scan() 
#79.98 80.04 80.02 80.04 80.03 80.03 80.04 79.97 80.05 80.03 80.02 80.00 80.02 
B <- scan()
#80.02 79.94 79.98 79.97 79.97 80.03 79.95 79.97 

boxplot(A, B) 
t.test(A,B) 
var.test(A, B) 
t.test(A, B, var.equal=TRUE) 
wilcox.test(A,     B) 

plot(ecdf(A), do.points=FALSE, verticals=TRUE,xlim=range(A, B))        
plot(ecdf(B), do.points=FALSE, verticals=TRUE,add=TRUE) 
ks.test(A,B)
