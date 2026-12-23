#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects1.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('drugSideEffects_questionale.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    out_file = open('drugSideEffects_some_questionable.csv','w')
    matched_times = 0
    for i in range(rows1):
        line = lines1[i].strip()
        items  = line.split('\t')
        currentCID_8_diget = items[0][4:]
        print(str(currentCID_8_diget)+'**************')

        in_the_traing_data = False
        for j in range(rows2):
            info = lines2[j].strip()
            pieces  = info.split('\t')
            infoCID_8_diget = pieces[0][4:]
            if currentCID_8_diget == infoCID_8_diget:
                in_the_traing_data = True
                matched_times += 1
                out_file.write(','.join(pieces[:]) + ','+','.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID_8_diget)+'===================================')
                break
        print(matched_times)
         
    sourcefile.close()
    training_drug_name_file.close()
    out_file.close()
if __name__ == "__main__": main()

