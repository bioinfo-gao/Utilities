#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_indication-working.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugIndication1.tsv','w')
    earlierCID = None 
    sideEffects = [] 
    
    count=0
    for line in lines:
        if len(line)>0:
            infoList = line.strip().split('\t')
            currentCID = infoList[0] 
            MEDDRA_Level=infoList[1]
            currentSideEffect = infoList[2]
            if earlierCID == None or earlierCID == currentCID: 
                if MEDDRA_Level.strip() == 'PT': 
                    sideEffects.append(currentSideEffect)
            
                #sideEffects.append(currentSideEffect)
                if line == lastLine:
                    print(lastLine)
                    effectsSet = set(sideEffects)
                    effectsList = list(effectsSet)
                    outfile.write(currentCID + '\t')
                    for item in effectsList:
                       outfile.write(item + '\t')
                    outfile.write('\n')
                    del sideEffects[:] 
                    #del sideEffects 
            '''
         else:
            count +=1
            #print(sideEffects)
            print(str(count) +'\n')
            effectsSet = set(sideEffects)
            effectsList = list(effectsSet)
            outfile.write(earlierCID + '\t')
            for item in effectsList:
                outfile.write(item + '\t')
            outfile.write('\n')
            del sideEffects[:]
            sideEffects = []
            sideEffects.append(currentSideEffect)
            '''
        earlierCID = infoList[0] 
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
