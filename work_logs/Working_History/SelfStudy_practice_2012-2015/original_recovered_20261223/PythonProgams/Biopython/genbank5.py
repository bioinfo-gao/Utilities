from Bio import SeqIO
all_species = []

for seq_record in SeqIO.parse("ls_orchid.gbk","genbank"):
        all_species.append(seq_record.description.split()[0])

print(all_species)
