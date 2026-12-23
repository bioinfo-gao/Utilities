#fh2=open('C:\\Dropbox\\Codes\\PythonProgams\\FOR_bioinformatics\\seqA.fas')
fh2=open('seqA.fas')
myfile=fh2.read()
name = myfile.split('\n')[0][1:]
print(name)
sequence=''.join(myfile.split('\n')[1:])
print(sequence)
fh2.close()
