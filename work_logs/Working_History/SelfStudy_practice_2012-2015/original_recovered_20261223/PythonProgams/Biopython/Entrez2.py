import os
from Bio import SeqIO
from Bio import Entrez
Entrez.email= "A.N.Other@example.com"
filename= "gi_186972394.gbk"
if not os.path.isfile("gbkfile1"):
    net_handle=Entrez.efetch(db="nucleotide",id="186972394", rettype="gb",retmode="text")
    out_handle=open("gbkfile1","w")
    out_handle.write(net_handle.read())
    out_handle.close()
    net_handle.close()
print("saved")
print("Parsing...")
record = SeqIO.read("gbkfile1","genbank")
print (record)
