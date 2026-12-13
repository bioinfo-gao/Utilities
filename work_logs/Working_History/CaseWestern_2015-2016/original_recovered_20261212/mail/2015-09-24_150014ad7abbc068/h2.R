# obtaining data
#install.packages("alr3", dependencies=TRUE) # installation may not be necessay
library(alr3) 
UN3
x=na.omit(UN3) # remove the missing data, such as the data is the same with the one in stat machine

# pairwise plot
pairs(x)

# one predictor linear model
y=lm(x$PPgdp~x$Purban)
summary(y)
y=lm(x$PPgdp~x$Fertility)
summary(y)

# one predictor linear model with transformations
scatterplot(x$Purban,log(x$PPgdp),xlab="Purban",ylab="log(PPgdp)",boxplot="F",smooth="F")
scatterplot(log(x$Fertility),log(x$PPgdp),xlab="log(Fertility)",ylab="log(PPgdp)",boxplot="F",smooth="F")
y=lm(log(x$PPgdp)~x$Purban)
summary(y)
y=lm(log(x$PPgdp)~log(x$Fertility))
summary(y)

# relationship between two predictors
y=lm(log(x$Fertility)~x$Purban)
summary(y)
scatterplot(x$Purban,log(x$Fertility),ylab="log(Fertility)",xlab="Purban",boxplot="F",smooth="F")
ex=log(x$Fertility)-(1.6948-0.0135*x$Purban)
ey=log(x$PPgdp)-(4.5809+0.0557*x$Purban)
scatterplot(ex,ey,xlab="e from log(Fertility) on Purban",ylab="e from log(PPgdp) on Purban",boxplot="F",smooth="F")

# two-predictor model
y=lm(log(x$PPgdp)~x$Purban+log(x$Fertility))
summary(y)

# adding predictors
y=lm(log(x$PPgdp)~x$Purban+log(x$Fertility)+log(x$Pop))
summary(y)
y=lm(log(x$PPgdp)~x$Purban+log(x$Fertility)+log(x$Pop)+log(x$ModernC))
summary(y)
y=lm(log(x$PPgdp)~x$Purban+log(x$Pop)+log(x$ModernC))
summary(y)
y=lm(log(x$PPgdp)~x$Purban+log(x$Fertility)+log(x$Pop)+log(x$ModernC)+log(x$Change+1.5)+log(x$Frate))
summary(y)

# other possible two-predictor models
y=lm(log(x$PPgdp)~(x$Purban+log(x$Pop))^2)
summary(y)
y=lm(log(x$PPgdp)~(x$Purban+log(x$ModernC))^2)
summary(y)












