inputseq=input(" enter a protein sequence: ")
protseq=inputseq.upper()
charge=-0.002
AAcharge={"C":-0.045,"D":-0.999,"E":-0.998,"H":-0.091,"K":1,"R":1, "Y":-0.001}
for aa in protseq:
    if aa in AAcharge:
        charge +=AAcharge[aa]
    else:
        pass
print(charge)
