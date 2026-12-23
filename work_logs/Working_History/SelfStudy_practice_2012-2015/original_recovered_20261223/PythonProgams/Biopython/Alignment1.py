import Bio.Alphabet
from Bio import Alphabet
from Bio.Alphabet import IUPAC
from Bio.Align.Generic import Alignment
from Bio.Seq import Seq

seq1 = 'MHQAIFIYQIGYPLKSGYIQSIRSPEYDNW' 
seq2 = 'MH--IFIYQIGYALKSGYIQSIRSPEY-NW' 

a= Alignment(Alphabet.Gapped(IUPAC.protein))
a.add_sequence("asp",seq1)
a.add_sequence("unk",seq2)
print(a)
print(str(a.get_seq_by_num(0)))
print(a.get_alignment_length())
print(a.get_column(2))

from Bio.Align.AlignInfo import SummaryInfo
summary= SummaryInfo(a)
print(summary)
print(summary.alignment)
