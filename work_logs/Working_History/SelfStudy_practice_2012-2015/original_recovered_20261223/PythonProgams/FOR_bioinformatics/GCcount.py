from Bio.Seq import Seq
from Bio.Alphabet import IUPAC
from Bio.SeqUtils import GC
my_seq= Seq("GTTCTTTTTACCCCCCTTTTGGGG",IUPAC.unambiguous_dna)
print(GC(my_seq))
print(my_seq[2:-6])
reverseC=my_seq.reverse_complement()
reverse=my_seq[::-1]
complment1=my_seq.complement()
print(reverseC)
print(my_seq)
print(reverse)
print(complment1)
