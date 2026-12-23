attach(faithful)
summary(eruptions) 
fivenum(eruptions)  
stem(eruptions) 
hist(eruptions)        ##  make the bins smaller, make a plot of density
hist(eruptions,seq(1.6,5.2,0.1), prob=TRUE)#
lines(density(eruptions, bw=0.1)) 
rug(eruptions)    #  show the actual data points 

plot(ecdf(eruptions),do.points=FALSE, verticals=TRUE)

#Check the right half (say eruptions of longer than 3? 
#fit a normal distribution and  overlay the fitted CDF. 
long <- eruptions[eruptions > 3] 
plot(ecdf(long),do.points=FALSE,verticals=TRUE) 
x <- seq(3,5.4,0.01)
lines(x,pnorm(x, mean=mean(long),sd=sqrt(var(long))),lty=3) 

#Quantile-quantile (Q-Q) plots can help us examine this more carefully.
par(pty="s")  #arrange for a square figure region 
qqnorm(long); qqline(long) 

# Let us compare the above with some simulated data from a  distribution
x <- rt(250, df = 5) 
qqnorm(x);  qqline(x) 

#We can make a Q-Q plot against the generating distribution by 
qqplot(qt(ppoints(250), df = 5), x, xlab = "Q-Q plot for t dsn")   
qqline(x)

#Finally, formal normality  (or  not) test.(Shapiro-Wilk test) 
shapiro.test(long) 

#Kolmogorov-Smirnov test
ks.test(long,"pnorm",mean = mean(long), sd =sqrt(var(long))) 
