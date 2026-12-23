#!/bin/python
import re,csv
import codecs

def main(): 
    
    sourcefile = open('../drugSideEffects_CNS_43Category_ALL_DRUGS_SID.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    #training_drug_name_file = open('2002-Doniger-2005-singapore-no-repeated-no-completed.csv')# encoding='utf-16') 
    #training_drug_name_file = open('gao-no-2002-no-sigapore.csv')# encoding='utf-16') 
    #training_drug_name_file = open('2005-singapore_No-2002-Doniger.csv')# encoding='utf-16') 
    training_drug_name_file = open('2002-Doniger_Name_CID_TO-SIDER-no-coflicts-with-sigapore.csv')# encoding='utf-16') 
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #training_file = open('2002-Doniger-2005-singapore-no-repeated-no-completed-cns.csv','w')
    #training_file = open('gao-no-2002-no-sigapore-cns.csv','w')
    #training_file = open('2005-singapore_No-2002-Doniger-cns.csv','w')
    training_file = open('2002-Doniger_Name_CID_TO-SIDER-no-coflicts-with-sigapore-cns.csv','w')

    matched_times = 0
    for j in range(1,rows2):
        info = lines2[j].strip()
        pieces  = info.split(',')
        infoCID = pieces[1].strip()

        founded = False
        for i in range(rows1):
            line = lines1[i].strip()
            items  = line.split('\t')
            currentCID = items[0].strip()
            
            if currentCID == infoCID:
                founded = True
                matched_times += 1
                training_file.write( ','.join(pieces[0:2]) + ','+','.join(items[1:]) + ',' + ','.join(pieces[2]) + '\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID)+'===================================')
                break
        print(matched_times)
        if founded == False:
            training_file.write( ','.join(pieces[0:2]) + '\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    training_file.close()
if __name__ == "__main__": main()

