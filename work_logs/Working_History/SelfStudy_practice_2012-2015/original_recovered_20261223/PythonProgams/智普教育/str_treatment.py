#s='abc.xbc..wzx...ydc....eeff'
s = 'abc..xbc..wzx..ydc..eeff'
print (s)
s=s.strip()
print ('after stripe() s = ',s)
a=s.find('..')
w1=s[:a]
print w1
b=a
i=0
while b<=len(s) and b!=-1:
    while s[a:(a+2)] == '..':
        a+=2
    b=s.find('..',a)
    if b!=-1:
        print s[a:b]
    else:
        print s[a:]
