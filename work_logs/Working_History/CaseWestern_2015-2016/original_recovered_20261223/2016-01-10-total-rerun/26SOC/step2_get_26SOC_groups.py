#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('mdhierz_asc_2_colums.txt') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('26SOC_grouping.tsv','w')
    earlier_SOC_name = None 
    SOC_sideEffects = [] 
    for line in lines:
        infoList = line.strip().split('$')
        PT_name = infoList[0] 
        SOC_name = infoList[1]
        print(SOC_name)
        
        if earlier_SOC_name == None or earlier_SOC_name == SOC_name: 
            SOC_sideEffects.append(PT_name)
            if line == lastLine:
                print("lastLine arrived")
                outfile.write(SOC_name + '\t')
                for item in SOC_sideEffects:
                    outfile.write(str(item) + '\t')
                outfile.write('\n')
                del SOC_sideEffects[:] 
                del SOC_sideEffects 
        else:
            outfile.write(earlier_SOC_name + '\t')
            for item in SOC_sideEffects:
                outfile.write(str(item) + '\t')
            outfile.write('\n')
            del SOC_sideEffects[:]
            SOC_sideEffects = []
            SOC_sideEffects.append(PT_name)

        earlier_SOC_name = infoList[1] 
        
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
