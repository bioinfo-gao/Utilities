from Bio import SeqIO
records = list(SeqIO.parse("ls_orchid.gbk","genbank"))

print("=======")
record_iterator= SeqIO.parse("ls_orchid","genbank")
first1 = record_iterator.next()
print(first1)
#print("呵呵")
