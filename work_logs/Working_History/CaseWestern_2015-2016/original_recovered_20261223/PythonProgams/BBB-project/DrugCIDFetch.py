#!/bin/python
import re,csv

def main():

    sourcefile = open('CID-drugName-working1.csv') # source file 
    outfile = open('CID-drugName-separated.csv','w')
    for line in sourcefile:
        infoList = line.strip().split(',')
        CID_and_Drug_Name = infoList[0].split('|') 
        CID = CID_and_Drug_Name[0] 
        drug = CID_and_Drug_Name[1] 
        #    outfile.write(drugName[i]+',')
        outfile.write(CID+','+ drug + ',' + infoList[1]+'\n')
        #outfile.write('\n')
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
