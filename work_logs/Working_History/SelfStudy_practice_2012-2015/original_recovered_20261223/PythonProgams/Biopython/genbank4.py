from Bio import SeqIO
all_species = [seq_record.annotations["organism"]for seq_record in
               SeqIO.parse("ls_orchid.gbk","genbank")]
   
print(all_species)
