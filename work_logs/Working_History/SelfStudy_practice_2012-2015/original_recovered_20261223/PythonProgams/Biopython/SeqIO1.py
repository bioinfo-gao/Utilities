from Bio import SeqIO
record= SeqIO.read("NC_005816.fna","fasta")
print(record)
print(record.id)
print(record.name)
print(record.description)
#print(record.annotation)
