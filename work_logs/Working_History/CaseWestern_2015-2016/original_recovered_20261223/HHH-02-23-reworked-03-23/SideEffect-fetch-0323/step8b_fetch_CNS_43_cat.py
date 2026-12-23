#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('1556_CID-drugSideEffects_CNS_43Category_in_line_sorted.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('2002-Doniger-In-SIDER-for-traning.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #remaining_file = open('SideEffects_26SOC_count_in_line_remainig.csv','w')
    training_file = open('2002-Doniger-Chemical_CNS43_trainig.csv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID = pieces[0].strip()

        founded = False
        for i in range(rows1):
            line = lines1[i].strip()
            items  = line.split('\t')
            CID = items[0].strip()
            currentCID_9_digit = CID.strip('CID')
            currentCID = currentCID_9_digit.lstrip('0')
            print(str(currentCID)+'**************')

            if currentCID == infoCID:
                founded = True
                matched_times += 1
                training_file.write( ','.join(pieces) + ','+','.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID)+'===================================')
                break
        print(matched_times)
        #if founded == False:
        #    remaining_file.write(','.join(items[:]) +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    #remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

