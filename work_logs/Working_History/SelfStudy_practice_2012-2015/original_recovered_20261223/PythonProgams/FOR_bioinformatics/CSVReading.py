tlen = 0; n = 0 
fh = open('B1.csv') 
fh.readline() 
for line in fh:
    data = line.split(",")
    tlen += int(data[1])
    n += 1 
print(tlen/float(n)) 
fh.close() 
