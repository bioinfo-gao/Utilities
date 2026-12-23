#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects_35Category_count.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugSideEffects_35Category_count_in_line.tsv','w')
    earlierCID = None 
    Nervous_sideEffects = [] 
    for line in lines:
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        currentSideEffectCatrgory = infoList[1]
        print(currentSideEffectCatrgory)
        currentSideEffectName = infoList[2]
        print(currentSideEffectName)
        #currentSideEffectMatch = (infoList[1],infoList[2])
        #currentSideEffect = list(currentSideEffectMatch)
        
        if earlierCID == None or earlierCID == currentCID: 
            Nervous_sideEffects.append(currentSideEffectCatrgory)
            Nervous_sideEffects.append(currentSideEffectName)
            if line == lastLine:
                print(lastLine)
                #effectsSet = set(Nervous_sideEffects)
                #effectsList = list(effectsSet)
                outfile.write(currentCID + '\t')
                #for item in effectsList:
                for item in Nervous_sideEffects:
                    outfile.write(str(item) + '\t')
                outfile.write('\n')
                del Nervous_sideEffects[:] 
                del Nervous_sideEffects 
        else:
            #effectsSet = set(Nervous_sideEffects)
            #effectsList = list(effectsSet)
            outfile.write(earlierCID + '\t')
            for item in Nervous_sideEffects:
                outfile.write(str(item) + '\t')
            outfile.write('\n')
            del Nervous_sideEffects[:]
            Nervous_sideEffects = []
            Nervous_sideEffects.append(currentSideEffectCatrgory)
            Nervous_sideEffects.append(currentSideEffectName)
        earlierCID = infoList[0] 
        
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
