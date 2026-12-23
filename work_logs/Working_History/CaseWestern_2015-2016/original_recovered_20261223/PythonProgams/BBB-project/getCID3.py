#!/bin/python
import re,csv

def main():

    sourcefile = open('Drug-My_Progject/BBB-total-training-with-alias.csv') # source file 
    outfile = open('drugName.csv','w')
    for line in sourcefile:
        drugName=line.strip().split(',')
        length=(len(drugName))
        for i in range(len(drugName)):
            if drugName[i]=='':
               continue
            else:
               drugName[i]=drugName[i].strip() 
            outfile.write(drugName[i]+',')
        outfile.write('\n')
    sourcefile.close()
    outfile.close()

    sourcefile = open('drugName.csv') # source file 
    CIDfile = open('Drug-My_Progject/app_drug_cid_name_map.txt') #CID  
    CIDlines=CIDfile.readlines()
    outfile = open('CID-with-drugName.csv','w')
    for line in sourcefile:
        drugName=line.strip(',\n').split(',')
        length=(len(drugName))
        for i in range(len(drugName)-1):
            foundCount = 0 
            for CIDline in CIDlines:
                if re.search(drugName[i], CIDline, re.IGNORECASE):
                    outfile.write(CIDline.strip() + ','+ drugName[-1])
                    foundCount += 1
            if foundCount == 0:
                outfile.write(drugName[i]+','+drugName[-1])
        outfile.write('\n')
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
