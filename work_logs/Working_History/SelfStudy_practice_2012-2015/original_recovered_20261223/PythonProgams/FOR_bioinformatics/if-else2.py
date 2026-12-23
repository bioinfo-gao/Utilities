trans = {"A":"Ala","N":"Asn","D":"Asp","C":"Cys"} 
aa = input("Enter one letter for AA: ") 
if aa in trans:
    print("The three letter code for "+aa+" is: "+trans[aa]) 
else:
    print ("sorry, your selction is not here")

