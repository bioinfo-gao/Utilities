import csv
tlen = 0; n = 0 
lines = csv.reader(open('B1.csv')) 
lines.next() 
for line in lines:
    tlen += int(line[1])
    n += 1 
print(lines) 

