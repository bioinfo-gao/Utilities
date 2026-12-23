#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_label_indications-15-10.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugIndication-PT-only.tsv','w')
    earlierCID = None 
    sideEffects = [] 

    for line in lines:
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        MEDDRA_Level=infoList[1]
        currentSideEffect = infoList[2]

        if (earlierCID == None or earlierCID == currentCID):
            if MEDDRA_Level.strip() == 'PT': 
                sideEffects.append(currentSideEffect)
            if line == lastLine:
                print(lastLine)
                effectsSet = set(sideEffects)
                effectsList = list(effectsSet)
                outfile.write(currentCID + '\t')
                for item in effectsList:
                    outfile.write(item + '\t')
                outfile.write('\n')
                del sideEffects[:] 
                del sideEffects 

        else:
            if MEDDRA_Level.strip() == 'PT': 
                sideEffects.append(currentSideEffect)
            effectsSet = set(sideEffects)
            effectsList = list(effectsSet)
            outfile.write(earlierCID + '\t')
            for item in effectsList:
                outfile.write(item + '\t')
            outfile.write('\n')
            del sideEffects[:]
            sideEffects = []
            sideEffects.append(currentSideEffect)
        earlierCID = infoList[0] 

    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
