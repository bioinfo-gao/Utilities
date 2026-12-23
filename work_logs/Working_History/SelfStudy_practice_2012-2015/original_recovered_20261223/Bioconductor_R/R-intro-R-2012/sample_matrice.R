d  <-  outer(0:9, 0:9)   
d      
fr <-  table(outer(d,      d,  "-"))       
fr  
plot(as.numeric(names(fr)), fr, type="h", xlab="Determinant", ylab="Frequency") 

q1= array(1:20, dim=c(4,5))
q1
t1=t(q1)# transpose
t1
q1%*%t1 # matrix product in linara algebra
t1%*%q1 # matrix product in linara algebra

x1= array(1:9, dim=c(3,3))
x2=t(x1)# transpose
x1*x2 # the element product in the same place
eigen(x1)
diag(x1)

c1=c(2,1,0,1)
c2=c(1,-3,2,4)
c3=c(-5,0,-1,-7)
c4=c(1,-6,2,6)
CCCM= cbind(c1,c2,c3,c4)
vec=as.vector(CCCM)
CCCM
b1=c(8,9,-5,0)
solve(CCCM,b1)