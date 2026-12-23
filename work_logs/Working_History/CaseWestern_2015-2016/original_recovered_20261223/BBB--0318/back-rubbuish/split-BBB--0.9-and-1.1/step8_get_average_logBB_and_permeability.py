#!/bin/python
import re,csv,codecs

def main(): 
    
    sourcefile = open('2003-2006-2015-2004-logB-marked-tab4_in_line_sorted3.tsv', encoding='utf-16') 
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('2003-2006-2015-2004-average-and-permeability.tsv','w')

    for line in lines:
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        drugName = infoList[1]
        currentSideEffectMatch = infoList[2:]
        length = len(currentSideEffectMatch)
        
        total=0
        count=0 
        for i in range(length):
            if currentSideEffectMatch[i] !='':
                total += float(currentSideEffectMatch[i])
                count +=1
            if count !=0: 
                average=round(total/count, 3)
        print(count) 
        print(average) 
        outfile.write(currentCID + '\t' + drugName + '\t')
        #for key in sorted(Category_effects.keys()):
        outfile.write(str(average)+'\t')
        if average > -0.9:
            outfile.write('Y'+'\t')
        if average < -1.1:
            outfile.write('N'+'\t')
        outfile.write( '\n')

    sourcefile.close()
    outfile.close()
        
if __name__ == "__main__": main()
