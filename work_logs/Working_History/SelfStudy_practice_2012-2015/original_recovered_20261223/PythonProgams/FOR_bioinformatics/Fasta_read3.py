fh2=open('C:\\Users\\bao\\Desktop\\Python32\\bio\\seqA.fas.txt')
firstline=fh2.readline()
name = firstline[1:-1]
sequence=""
print(name)
for line in fh2:
    sequence +=line.replace('\n','')
print(sequence)
fh2.close()
