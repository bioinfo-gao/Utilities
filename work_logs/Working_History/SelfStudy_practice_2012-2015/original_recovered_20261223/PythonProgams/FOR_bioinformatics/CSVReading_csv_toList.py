import csv
tlen = 0; n = 0 
data = list(csv.reader(open('B1.csv')))
print(data[1][1])
for line in range(1,len(data)):
   tlen += int(data[line][1])
   n += 1 
print(tlen/float(n)) 
 
#alterbative:
#for line in range(1,len(data)):
#   tlen += int(data[line][1])
#print(tlen/float(len(data)-1)) 
