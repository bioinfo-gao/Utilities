#!/bin/python
import re,csv

def main():

    sourcefile = open('total-data.tsv') # source file 
    CIDfile = open('drugSideEffects_trainig-no-nutrion-topical.csv')
    CIDlines=CIDfile.readlines()
    outfile = open('My_classification-Chemical-info-drugName-CID.tsv','w')
    for line in sourcefile:
        drugInfo=line.strip('\n').split('\t')
        drugName=drugInfo[0].strip().lower()
        drugClass=drugInfo[-1]
        foundCount = 0 
        for CIDline in CIDlines:
            drug_CID=CIDline.split(',')
            drug=drug_CID[1].strip().lower()
            CID=drug_CID[0].strip()
            MyClassification=drug_CID[2]
            if drugName==drug:
                outfile.write(CID +'\t'+ '\t'.join(drugInfo) +'\t'+  MyClassification + '\n')
                foundCount += 1
                break  
        #if foundCount == 0:
            #outfile.write(drugName+'\t'+'\t'+ drugClass +'\n')
                #break 
        #outfile.write('\n')
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
