def protcharge(AAseq):
    """ Returns the net charge of a protein sequence """
    protseq = AAseq.upper()
    charge = -0.002
    AACharge = {"C":-.045,"D":-.999,"E":-.998,"H":.091,"K":1,"R":1,"Y":-.001}
    for aa in protseq:
        charge += AACharge.get(aa,0) 
    return charge 
