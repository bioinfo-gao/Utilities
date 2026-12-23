from Bio import SeqIO
my_snp=4350
record= SeqIO.read("NC_005816.gb","genbank")
print(record)
print("====================")
for feature in record.features:
    if my_snp in feature:
        print(feature.type,len(record)    )
    
