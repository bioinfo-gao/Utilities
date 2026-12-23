#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('1430-SID-drugSideEffects1.tsv')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('drugSideEffects_CNS_43Category_in_line_sorted.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('drugSideEffects_CNS_43Category_ALL_DRUGS.tsv','w')

    for j in range(rows1):
        matched = False
        line = lines1[j].strip()
        items  = line.split('\t')
        SID = items[0]
        for i in range(rows2):
            sline = lines2[i].strip()
            sitems  = sline.split('\t')
            this_SID = sitems[0]
            if SID==this_SID:
                matched = True
                output_file.write(sline+'\n')
                break
        if matched == False:
            no_match_string= ('\t'+ str(0)) * 43 
            output_file.write(SID + no_match_string + '\n')
       
    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()

