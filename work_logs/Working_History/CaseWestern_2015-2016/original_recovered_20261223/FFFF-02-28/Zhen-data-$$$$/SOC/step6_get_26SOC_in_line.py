#!/bin/python
import re,csv

def main(): 
    
    #sourcefile = open('SideEffects_26SOC_count.tsv') # source file
    sourcefile = open('Indication_26SOC_count.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    #outfile = open('SideEffects_26SOC_count_in_line.tsv','w')
    outfile = open('Indication_26SOC_count_in_line.tsv','w')
    earlierCID = None 
    SOC_sideEffects = [] 
    for line in lines:
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        currentSideEffectCatrgory = infoList[1]
        print(currentSideEffectCatrgory)
        currentSideEffectName = infoList[2]
        print(currentSideEffectName)
        
        if earlierCID == None or earlierCID == currentCID: 
            SOC_sideEffects.append(currentSideEffectCatrgory)
            SOC_sideEffects.append(currentSideEffectName)
            if line == lastLine:
                print(lastLine)
                outfile.write(currentCID + '\t')
                for item in SOC_sideEffects:
                    outfile.write(str(item) + '\t')
                outfile.write('\n')
                del SOC_sideEffects[:] 
                del SOC_sideEffects 
        else:
            outfile.write(earlierCID + '\t')
            for item in SOC_sideEffects:
                outfile.write(str(item) + '\t')
            outfile.write('\n')
            del SOC_sideEffects[:]
            SOC_sideEffects = []
            SOC_sideEffects.append(currentSideEffectCatrgory)
            SOC_sideEffects.append(currentSideEffectName)
        earlierCID = infoList[0] 
        
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
