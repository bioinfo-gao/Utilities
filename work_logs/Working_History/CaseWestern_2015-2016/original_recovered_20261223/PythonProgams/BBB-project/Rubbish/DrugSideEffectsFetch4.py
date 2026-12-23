#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_se.csv') # source file 
    lines = sourcefile.readlines()
    lastLine = lines[-1]
    outfile = open('drugSideEffects2.csv','w')
    earlierCID = None 
    sideEffects = [] 
    for line in lines:
        infoList = line.strip().split(',')
        currentCID = infoList[0] 
        currentSideEffect = infoList[5]
        if earlierCID == None or earlierCID == currentCID: # should remmber current CID or ealirerCID?
            sideEffects.append(currentSideEffect)
            '''
        elif line == lastLine:
            effectsSet = set(sideEffects)
            effectsList = list(effectsSet)
            outfile.write(currentCID + '\n')
            for item in effectsList:
                outfile.write(item + ',')
            outfile.write('\n')
            del sideEffects[:] 
            '''
        else:
            effectsSet = set(sideEffects)
            effectsList = list(effectsSet)
            outfile.write(earlierCID + '\n')
            for item in effectsList:
                outfile.write(item + ',')
            outfile.write('\n')
            del sideEffects[:]
            sideEffects = []
            sideEffects.append(currentSideEffect)
            earlierCID = infoList[0]


    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
