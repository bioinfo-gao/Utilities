#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_se.csv') # source file 
    outfile = open('drugSideEffects3.csv','w')
    earlierCID = None 
    sideEffects= [''] 
    for line in sourcefile:
        infoList = line.strip().split(',')
        currentCID = infoList[0] 
        currentSideEffect = infoList[5]
        if earlierCID == None or earlierCID == currentCID: 
            #sideEffects.append(currentSideEffect)
            sideEffects.append("string")
        else:
            SetOfSideEffects = set(sideEffects)
            NoneRepeatedSideEffects = list(SetOfSideEffects)
            outfile.write(earlierCID + '\n')
            for item in NoneRepeatedSideEffects:
                outfile.write(item+',')
            outfile.write('\n')
            sideEffects = []
            sideEffects = sideEffects.append(currentSideEffect)
        #outfile.write(CID+','+ sideEffects + '\n')
        earlierCID = infoList[0] 
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
