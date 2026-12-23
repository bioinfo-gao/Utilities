#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('160304Done-1208-combined-with-0125-Zhen_Name_CID_TO-SIDER.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('SideEffects_26SOC_count_in_line_sorted.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #remaining_file = open('SideEffects_26SOC_count_in_line_remainig.csv','w')
    training_file = open('160304-SideEffects_26SOC_count_in_line_trainig.csv','w')

    matched_times = 0
    for i in range(rows1):
        line = lines1[i].strip()
        items  = line.split(',')
        currentCID = items[1].strip()
        #print(str(currentCID_8_diget)+'**************')

        in_the_traing_data = False
        for j in range(rows2):
            info = lines2[j].strip()
            pieces  = info.split('\t')
            infoCID = pieces[0].strip()
            if currentCID == infoCID:
                in_the_traing_data = True
                matched_times += 1
                training_file.write(items[0]+ ',' +','.join(pieces[:]) + ',' +items[2]+'\n')
                print(str(matched_times)+'===================================')
                #print(str(currentCID_8_diget)+'===================================')
                break
        print(matched_times)
        #if in_the_traing_data == False:
        #    remaining_file.write(','.join(items[:]) +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    training_file.close()
if __name__ == "__main__": main()

