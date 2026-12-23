class NotDNAException(Exception):
    """ A user-defined exception. """
    def __init__(self, dna):
        self.dna = dna
    def __str__(self):
        for nt in self.dna:
            if nt not in 'atcg':
                return nt 


dnaseq = 'agcttacagt' 
if set(dnaseq) != set('atcg'):
    raise NotDNAException(dnaseq) 
else:
    print ("OK") 
