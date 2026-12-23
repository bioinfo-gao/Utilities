fh2=open('C:\\Users\\bao\\Desktop\\Python32\\bio\\seqA.fas.txt')
myfile=fh2.read()
name = myfile.split('\n')[0][1:]
print(name)
sequence=''.join(myfile.split('\n')[1:])
print(sequence)
