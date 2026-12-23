state <- c("tas","sa", "qld", "nsw", "nsw","nt","wa", "wa", "qld", "vic",
     "nsw", "vic","qld", "qld","sa", "tas","sa", "nt", "wa", "vic","qld","nsw",
     "nsw", "wa", "sa", "act", "nsw", "vic", "vic", "act") 

statef <- factor(state) 

print(levels(statef))
print(statef)

incomes <-c(60, 49, 40, 61, 64, 60, 59, 54, 62, 69, 70, 42, 56, 61, 61, 61, 
        58, 51, 48, 65, 49, 49, 41, 48, 52, 46, 59, 46, 58, 43) 

incMeans = tapply(incomes, statef, mean)

print(incMeans)

stderr  <- function(x)  sqrt(var(x)/length(x)) 

incSter <- tapply(incomes, statef, stderr)

print(incSter) 

statefr= table(statef) #equal to: statefr <- tapply(statef,statef,length) 
factor(cut(incomes,breaks=35+10*(0:7)))-> incomef 
table(incomef,statef) 