"""
alignments in Fasta format.
"""
import string
import os

# from biopython
from Bio import Fasta
from Bio import Alphabet
from Bio.Align.Generic import Alignment
from Bio.Alphabet import IUPAC

def parse_file(file_name, type = 'DNA'):
    #only DNA or RNA ACCEPTED
    if type.upper() == 'DNA':
        alphabet = IUPAC.ambiguous_dna
    elif type.upper() == 'RNA':
        alphabet = IUPAC.ambiguous_rna
    else:
        raise ValueError("Uncorect molecular type %s. only DNA or RNA accepted" % type)

    # the new alignment object
    fasta_align = FAlignment(Alphabet.Gapped(alphabet))

    # parse the file and fill up
    alignment_file = open(file_name, 'r')
    par = Fasta.RecordParser()
    iterator = Fasta.Iterator(alignment_file, par)
    cur_align = iterator.next()
    while cur_align:
        fasta_align.add_sequence(cur_align.title, cur_align.sequence)
        cur_align = iterator.next()
    return fasta_align

class FAlignment(Alignment):
    #the Fasta Alignment format without gaps
    def __init__(self, alphabet = Alphabet.Gapped(IUPAC.ambiguous_dna)):
        Alignment.__init__(self, alphabet)

    def __str__(self):
        #alignment info.
        return_string = ''
        for item in self._records:
            new_f_record = Fasta.Record()
            new_f_record.title = item.description
            new_f_record.sequence = item.seq.data
            return_string = return_string + str(new_f_record) + os.linesep + os.linesep
        return string.rstrip(return_string) + os.linesep

