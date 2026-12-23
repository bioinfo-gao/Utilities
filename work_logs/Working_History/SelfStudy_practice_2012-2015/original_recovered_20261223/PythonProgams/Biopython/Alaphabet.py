import Bio.Alphabet
print(Bio.Alphabet.ThreeLetterProtein.letters)

from Bio.Alphabet import IUPAC
print(IUPAC.unambiguous_dna.letters)
print(IUPAC.ambiguous_dna.letters)
print(IUPAC.IUPACProtein.letters)
print(IUPAC.ExtendedIUPACDNA.letters)

from Bio.Seq import Seq
seq1=Seq("CCGGGTTAAAAAAGG",Bio.Alphabet.IUPAC.unambiguous_dna)
print(seq1)
for s  in seq1:
    print (s)
for index, nt in enumerate(seq1):
    print (index, nt)
print(seq1.count("AA"))
print(seq1.alphabet)
print(seq1.transcribe())
print(seq1.translate())

RNA1=seq1.transcribe()
print(RNA1.back_transcribe())
print(seq1[:3])
print(seq1[::-1])
print(seq1[-1])
print(len(seq1))
muts1=seq1.tomutable()
muts1.reverse()
print(muts1)
##SeqRecord()
##SeqRecord(seq1, id='001', name='My Sequence')
##print(SeqRecord)

