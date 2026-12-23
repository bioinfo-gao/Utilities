#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects1.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('drugSideEffects_35Category_count_in_line.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    output_file = open('drug_with_out_nervous_effect.csv','w')
    matched_times = 0
    for i in range(1,rows1):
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
                break
        print(matched_times)
        if in_the_traing_data == False:
            output_file.write(items[0] +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    output_file.close()
if __name__ == "__main__": main()

