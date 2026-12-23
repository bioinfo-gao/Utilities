from Bio import SeqIO
records = list(SeqIO.parse("ls_orchid.gbk","genbank"))

print("Found %i records" %len(records))

print ("The last record")
last= records[-1] 
print(last.id)
print(repr(last.seq))
print(len(last))

print ("The First record")
first = records[0] 
print(first.id)
print(repr(first.seq))
print(len(first))


