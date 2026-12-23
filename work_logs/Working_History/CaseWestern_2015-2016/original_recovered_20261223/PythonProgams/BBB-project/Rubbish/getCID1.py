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

if __name__ == "__main__": main()
