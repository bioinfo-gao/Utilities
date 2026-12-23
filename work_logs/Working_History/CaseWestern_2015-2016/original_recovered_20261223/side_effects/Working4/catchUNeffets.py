#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects_count.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('CID-drugName-separated.csv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    remaining_file = open('drugSideEffects_count_remainig.csv','w')
    training_file = open('drugSideEffects_count_trainig.csv','w')
    remaining_title_line= 'DrugID' + ',' + 'CNS_Effects_count' + ',' + 'possible_Effects_count' + ',' + 'Maybe_Effects_count' + ',' + 'Alittle_Effects_count'
    training_title_line= 'DrugID' + ',' + 'drugName'+ ','+ 'CNS+Permeability'+','+'CNS_Effects_count' + ',' + 'possible_Effects_count' + ',' + 'Maybe_Effects_count' + ',' + 'Alittle_Effects_count'
    remaining_file.write(remaining_title_line + '\n')
    training_file.write( training_title_line + '\n')
    matched_times = 0
    for i in range(1,rows1):
        line = lines1[i].strip()
        items  = line.split(',')
        currentCID_8_diget = items[0][4:]
        print(str(currentCID_8_diget)+'**************')

        in_the_traing_data = False
        for j in range(rows2):
            info = lines2[j].strip()
            pieces  = info.split(',')
            infoCID_8_diget = pieces[0][4:]
            if currentCID_8_diget == infoCID_8_diget:
                in_the_traing_data = True
                matched_times += 1
                training_file.write(info + ','+','.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID_8_diget)+'===================================')
                break
        print(matched_times)
        if in_the_traing_data == False:
            #remaining_file.write(currentCID + ',' + str(CNS_Effects_count) + ',' + str(possible_Effects_count) + ',' + str(maybe_Effects_count) +','+ str(alittle_Effects_count) +'\n')
            remaining_file.write(line +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

