from Bio import SearchIO
blast_qresult = SearchIO.read('output_test.txt', 'blast-text')
#filehandler=open('blastresult.txt','w')
#filehandler.write(blast_qresult)
#filehandler.close()
print(blast_qresult)
