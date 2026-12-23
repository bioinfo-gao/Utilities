protseq = input("Enter protein sequence: ").upper() 
charge = -0.002 
AACharge = {"C":-.045,"D":-.999,"E":-.998,"H":.091, "K":1,"R":1,"Y":-.001} 
for aa in protseq:
    if aa in AACharge:
        print (aa)
        charge += AACharge[aa]
    else:
        pass 
print(charge) 
