state <- c("tas",    "sa",    "qld",   "nsw",   "nsw",    "nt",    "wa",
              "wa",   "qld",   "vic",   "nsw",   "vic",    "qld",   "qld",   
              "sa",   "tas",   "sa",    "nt",    "wa",    "vic",    "qld",  
              "nsw",   "nsw",   "wa",  "sa",    "act",   "nsw",   "vic",   
              "vic",   "act") 
statef <-  factor(state) 
incomes <-  c(60,   49,  40,  61,  64,  60,  59,  54,  62,  69,  70,  42, 
                 56,   61,  61,  61,  58,  51,  48,  65,  49,  49,  41,  48,
                 52,   46,  59,  46,  58,  43) 
incmeans <- tapply(incomes, statef, mean)
incmeans2 <- tapply(incomes, statef, var)

#incmeans3 <- tapply(incomes, statef, mean,var) # 必须只能是一个函数

stderr    <-  function(x)       sqrt(var(x)/length(x)) 
incmeans4 <- tapply(incomes, statef, stderr) 
print(incmeans) 
print(incmeans2) 

#print(incmeans3) 

print(incmeans4) 