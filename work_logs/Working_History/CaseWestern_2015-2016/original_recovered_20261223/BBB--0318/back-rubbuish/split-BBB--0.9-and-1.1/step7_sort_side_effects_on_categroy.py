#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('2003-2006-2015-2004-logB-marked-tab4_in_line.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('2003-2006-2015-2004-logB-marked-tab4_in_line_sorted.tsv','w')

    for line in lines:
        #Category_effects =  OrderedDict([('D1', ''), ('D2', ''), ('D4', ''), ('D5', ''), ('D6', '')])
        Category_effects =  dict([('D1', ''), ('D2', ''), ('D4', ''), ('D5', ''), ('D6', '')])
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        drugName = infoList[1]
        currentSideEffectMatch = infoList[2:]
        length = len(currentSideEffectMatch)
         
        for i in range(0,length,2):
            index=currentSideEffectMatch[i]  
            print(currentSideEffectMatch[i+1]) 
            try:
                Category_effects[index] = currentSideEffectMatch[i+1] 
            except:
                pass
 
        outfile.write(currentCID + '\t' + drugName + '\t')
        for key in sorted(Category_effects.keys()):
            outfile.write(Category_effects[key]+'\t')
        outfile.write( '\n')

    sourcefile.close()
    outfile.close()
        
if __name__ == "__main__": main()
