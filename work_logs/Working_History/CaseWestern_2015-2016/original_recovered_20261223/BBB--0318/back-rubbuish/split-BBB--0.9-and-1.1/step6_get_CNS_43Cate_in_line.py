#!/bin/python
import re,csv,codecs

def main(): 
    
    sourcefile = open('2003-2006-2015-2004-logB-marked-tab4.tsv',encoding='utf-16') 
    lines = sourcefile.readlines() 
    length=len(lines)
    lastLine = lines[-1]
    outfile = open('2003-2006-2015-2004-logB-marked-tab4_in_line.tsv','w')
    earlierCID = None 
    Nervous_sideEffects = [] 
    for i in range(length):
        infoList = lines[i].strip().split('\t')
        currentCID = infoList[0] 
        drugName = infoList[1]
        if i>=1: 
            earlier_drugName = lines[i-1].strip().split('\t')[1]  
        currentSideEffectCatrgory = infoList[3]
        print(currentSideEffectCatrgory)
        currentSideEffectName = infoList[2]
        print(currentSideEffectName)
        
        if earlierCID == None or earlierCID == currentCID: 
            Nervous_sideEffects.append(currentSideEffectCatrgory)
            Nervous_sideEffects.append(currentSideEffectName)
            if lines[i] == lastLine:
                print(lastLine)
                outfile.write(currentCID + '\t' + drugName + '\t')
                for item in Nervous_sideEffects:
                    outfile.write(str(item) + '\t')
                outfile.write('\n')
                del Nervous_sideEffects[:] 
                del Nervous_sideEffects 
        else:
            outfile.write(earlierCID + '\t'+ earlier_drugName + '\t' )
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
