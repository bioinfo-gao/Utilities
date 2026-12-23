#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_se.csv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugSideEffects_test1.csv','w')
    earlierCID = None 
    sideEffects = [] 
    count=0
    for line in lines:
        infoList = line.strip().split(',')
        currentCID = infoList[0] 
        currentSideEffect = infoList[5]
        if currentCID == 'CID100000444':
            count += 1 
            sideEffects.append(currentSideEffect)
            #if line == lastLine: 
            print(count, infoList[5]) 
    '''
    effectsSet = set(sideEffects)
    effectsList = list(effectsSet)
    #outfile.write( currentCID + '\n')
    for item in effectsList:
        outfile.write(item + '\n')
    #outfile.write('\n')
    del sideEffects[:]
    sideEffects = []
    '''        
    sourcefile.close()
    outfile.close()
    
if __name__ == "__main__": main()
