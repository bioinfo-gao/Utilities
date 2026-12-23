#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects_count_trainig-remove-nutrion-and-local-use_254.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    whole_drug_file = open('drugSideEffects1.tsv') # source file
    lines2 = whole_drug_file.readlines() 
    rows2 = len(lines2)
    output_file = open('drugSideEffects_in_the_training_set.tsv','w')
    matched_times = 0
    for i in range(1,rows1):
        line = lines1[i].strip()
        items  = line.split(',')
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
                output_file.write(info +'\n')
                #print(str(matched_times)+'===================================')
                #print(str(currentCID_8_diget)+'===================================')
                break
        print(matched_times)
        if in_the_traing_data == False:
            print(items[0] + 'not founded')
         
    sourcefile.close()
    whole_drug_file.close()
    output_file.close()
if __name__ == "__main__": main()

