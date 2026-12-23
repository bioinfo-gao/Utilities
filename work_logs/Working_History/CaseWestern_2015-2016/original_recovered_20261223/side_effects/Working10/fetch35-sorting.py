#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects_35Category_count_in_line.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugSideEffects_35Category_count_categoried.tsv','w')

    for line in lines:
        Category_effects = [0]*32
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        #currentSideEffectCatrgory = infoList[1:]
        #currentSideEffectName = infoList[2]
        currentSideEffectMatch = infoList[1:]
        length = len(currentSideEffectMatch)
        #print(currentSideEffectMatch)
        
         
        for i in range(0,length,2):
            index=int(currentSideEffectMatch[i])  
            Category_effects[index] =+1

        outfile.write(currentCID + '\t')
        outfile.write('\t'.join(str(x) for x in Category_effects)+'\n')
        #print('\t'.join(str(x) for x in Category_effects))
        '''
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
            Nervous_sideEffects.append(currentSideEffectMatch)
        earlierCID = infoList[0] 
        '''
    sourcefile.close()
    outfile.close()
        
if __name__ == "__main__": main()
