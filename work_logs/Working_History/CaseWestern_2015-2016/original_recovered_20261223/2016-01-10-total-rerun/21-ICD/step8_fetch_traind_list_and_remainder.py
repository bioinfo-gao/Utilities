#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('21_TOP_ICD_SideEffects_count_in_line_sorted.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    #training_drug_name_file = open('drugSideEffects_trainig-no-nutrion-topical.csv')
    training_drug_name_file = open('From_step_4_Training_SideEffects.tsv')
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    remaining_file = open('21_TOP_ICD_SideEffects_remainig.csv','w')
    training_file = open('21_TOP_ICD_SideEffects_trainig.csv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID_8_diget = pieces[1][4:]

        found = False
        for i in range(rows1):
            line = lines1[i].strip()
            items  = line.split('\t')
            currentCID_8_diget = items[0][4:]
            print(str(currentCID_8_diget)+'**************')

            if currentCID_8_diget == infoCID_8_diget:
                found = True
                matched_times += 1
                training_file.write( ','.join(pieces[0:3]) + ','+','.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID_8_diget)+'===================================')
                break
        print(matched_times)
        if found == False:
            remaining_file.write(','.join(items[:]) +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

