import csv 
tlen = 0 
data = list(csv.reader(open('B1.csv'))) 
for x in range(1,len(data)):
    tlen += int(data[x][1]) 
print (float(tlen)/(len(data)-1) )
