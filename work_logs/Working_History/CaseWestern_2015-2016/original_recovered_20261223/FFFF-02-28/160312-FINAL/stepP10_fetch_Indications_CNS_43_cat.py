#!/bin/python
import re,csv
import codecs

def main(): 
    
    #sourcefile = open('2002-Doniger-2005-singapore-no-repeated-no-completed-cns.csv') # source file
    #sourcefile = open('gao-no-2002-no-sigapore-cns.csv') # source file
    #sourcefile = open('2005-singapore_No-2002-Doniger-cns.csv') # source file
    sourcefile = open('2002-Doniger_Name_CID_TO-SIDER-no-coflicts-with-sigapore-cns.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('../Indications_CNS_43Category_ALL_DRUGS.tsv')# encoding='utf-16')
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #training_file = open('2002-Doniger-2005-singapore-no-repeated-no-completed-cns-Indications.csv','w')
    #training_file = open('gao-no-2002-no-sigapore-cns-Indications.csv','w')
    #training_file = open('2005-singapore_No-2002-Doniger-cns-Indications.csv','w')
    training_file = open('2002-Doniger_Name_CID_TO-SIDER-no-coflicts-with-sigapore-cns-Indication.csv','w')

    matched_times = 0
    for j in range(rows1):
        info = lines1[j].strip()
        pieces  = info.split(',')
        infoCID = pieces[1].strip()
        vector_length = len(pieces)

        founded = False
        for i in range(rows2):
            if len(lines2[i]) > 1:
                line = lines2[i].strip()
                items  = line.split('\t')
                currentCID = items[0].strip()
            
                if currentCID == infoCID:
                    founded = True
                    matched_times += 1
                    training_file.write( ','.join(pieces[0:(vector_length-1)]) + ',' + ','.join(items[1:]) + ',' + pieces[-1] + '\n')
                    print(str(matched_times)+'===================================')
                    print(str(currentCID)+'===================================')
                    break
        print(matched_times)
        #if founded == False:
        #    training_file.write( ','.join(pieces[0:2]) + '\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    training_file.close()
if __name__ == "__main__": main()

