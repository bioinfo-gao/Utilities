from Bio import Entrez
Entrez.email= "A.N.Other@example.com"
handle=Entrez.efetch(db="nucleotide", id="186972394",rettype="gb", retmode="text")
print(handle.read())

