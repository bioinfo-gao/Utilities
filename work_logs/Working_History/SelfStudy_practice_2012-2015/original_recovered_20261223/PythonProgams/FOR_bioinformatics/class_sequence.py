class Sequence:
    TranscriptionTable = {"A":"U","T":"A","C":"G","G":"C"}
    def __init__(self, seqstring):
        self.seqstring=seqstring.upper()
    def transcription(self):
        tt = ""
        for x in self.seqstring:
            if x in 'ATCG':
                tt += self.TranscriptionTable[x]
        return tt

    # Dictionary with restriction enzyme and the recognition sequence.
    EnzDict = {"EcoRI":"GAATTC","EcoRV":"GATATC"}
    def restriction(self,enz):
        try:
            return self.seqstring.count(Sequence.EnzDict[enz])
        except:
            return 0 


V1= Sequence("atgcatgggggggc")
print(V1.seqstring)
print(V1.transcription())

other_virus=Sequence('atgatatcggagaggatatcggtgtcaa') 
print(other_virus.transcription())
print(other_virus.restriction("EcoRV")) 

