ProtSeq = input("Protein sequence: ").upper() 
ProtDeg = {"A":4,"C":2,"D":2,"E":2,"F":2,"G":4,"H":2, "I":3,"K":2,"L":6,"M":1,"N":2,"P":4,"Q":2, "R":6,"S":6,"T":4,"V":4,"W":1,"Y":2} 
SegsValues=[]
SegsSeqs=[]
segment=ProtSeq[:15]
a=0

while len(segment)==15:
    #print (segment)
    degen = 0
    for x in segment:
        degen += ProtDeg.get(x,3.05)
        SegsValues.append(degen)
        print (SegsValues)
        SegsSeqs.append(segment)
        a += 1
        segment = ProtSeq[a:a+15]
        print (segment)


#print (SegsSeqs)
#print (segment)
print (min(SegsValues))
print (SegsSeqs[SegsValues.index(min(SegsValues))] )
