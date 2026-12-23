from Bio import SeqIO
from Bio import Entrez
Entrez.email = "AZ@example.com"
handle = Entrez.efetch(db="nucleotide", retmode="text", id="6273291",rettype="fasta")
##seq_record = SeqIO.read(handle,"fasta")

print(handle.read())
