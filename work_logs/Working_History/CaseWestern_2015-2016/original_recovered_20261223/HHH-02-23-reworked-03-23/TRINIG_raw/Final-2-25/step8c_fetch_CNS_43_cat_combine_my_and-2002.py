#!/bin/python
import re,csv
import codecs

def main(): 
    
    sourcefile = open('1556_CID-drugSideEffects_CNS_43Category_in_line_sorted.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('Zhen-pure-side-effects-combine-with2002-doniger-200-cori-remove-repeated-remove-conflict.tsv', encoding='utf-16') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #remaining_file = open('SideEffects_26SOC_count_in_line_remainig.csv','w')
    training_file = open('Zhen-pure-side-effects-for-traning-combine-with-2002-Doniger.csv','w')

    matched_times = 0
    for j in range(1,rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID = pieces[0].strip()

        founded = False
        for i in range(rows1):
            line = lines1[i].strip()
            items  = line.split('\t')
            currentCID = items[0].strip()
            currentCID_8_diget= currentCID[4:]
            thisCID=currentCID_8_diget.lstrip('0')
            print(thisCID)
            
            if thisCID == infoCID:
                founded = True
                matched_times += 1
                training_file.write( ','.join(pieces) + ','+','.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID)+'===================================')
                break
        print(matched_times)
        if founded == False:
            training_file.write( ','.join(pieces) + '\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    #remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

