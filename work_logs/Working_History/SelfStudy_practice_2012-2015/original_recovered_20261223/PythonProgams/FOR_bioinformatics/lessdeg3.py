protseq = input("Protein sequence: ").upper() 
protdeg = {"A":4,"C":2,"D":2,"E":2,"F":2,"G":4,"H":2, "I":3,"K":2,"L":6,
           "M":1,"N":2,"P":4,"Q":2,"R":6,"S":6,"T":4,"V":4,"W":1,"Y":2} 
tem = max(protdeg.values())*15
seq=""
for n in range(len(protseq)-15):
    degen = 0
    for x in protseq[n:n+15]:
        degen += protdeg.get(x,3.05)
    if degen < tem:
        tem=degen
        seq = protseq[n:n+15]
print (tem,seq) 
