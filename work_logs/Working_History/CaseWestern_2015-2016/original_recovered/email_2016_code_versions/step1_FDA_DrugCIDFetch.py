#!/bin/python
import re,csv

def main():

    sourcefile = open('drug_cid_name_map.txt') # source file 
    outfile = open('Drug_CID-Name-separated.tsv','w')
    for line in sourcefile:
        CID_and_Drug_Name = line.split('|') 
        CID = CID_and_Drug_Name[0] 
        drug = CID_and_Drug_Name[1].strip() 
        #    outfile.write(drugName[i]+',')
        outfile.write(drug+'\t'+ CID +'\n')
        #outfile.write('\n')
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
