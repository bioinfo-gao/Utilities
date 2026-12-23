def protcharge(AAseq):
    protseq= AAseq.upper()
    charge= -0.002
    AAcharge ={"C":-0.45, "D":-0.999,"E":-0.998,"H":0.091, "K":1,"R":1,"Y":-0.001}
    for aa in protseq:
        charge += AAcharge.get(aa,0)
    return charge

    
