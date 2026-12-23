#!/bin/python
import re,csv

def main():

    sourcefile = open('data/2002-2000-combine-remove-duplicated-conflicts-remove-no-official-name-for-training-3.csv') # source file 
    CIDfile = open('Drug_CID-Name-separated.tsv')
    CIDlines=CIDfile.readlines()
    outfile = open('Chemical-info-drugName-CID.tsv','w')
    for line in sourcefile:
        drugInfo=line.strip('\n').split(',')
        drugName=drugInfo[0].strip().lower()
        drugClass=drugInfo[-1]
        foundCount = 0 
        for CIDline in CIDlines:
            drug_CID=CIDline.split('\t')
            drug=drug_CID[0].strip().lower()
            CID=drug_CID[1].strip()
            if drugName==drug:
                outfile.write(CID +'\t'+ '\t'.join(drugInfo) +'\n')
                foundCount += 1
                break  
        #if foundCount == 0:
            #outfile.write(drugName+'\t'+'\t'+ drugClass +'\n')
                #break 
        #outfile.write('\n')
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
