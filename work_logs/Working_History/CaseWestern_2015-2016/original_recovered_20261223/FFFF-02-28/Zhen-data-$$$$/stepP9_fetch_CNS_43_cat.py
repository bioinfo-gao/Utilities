#!/bin/python
import re,csv
import codecs

def main(): 
    
    sourcefile = open('drugSideEffects_CNS_43Category_ALL_DRUGS_SID.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    #training_drug_name_file = open('1208-Zhen_Name_CID_TO-SIDER.tsv')# encoding='utf-16') # source file
    #training_drug_name_file = open('0125-Zhen_Name_CID_TO-SIDER.tsv')# encoding='utf-16') # source file
    training_drug_name_file = open('1208-combined-with-0125-Zhen_Name_CID_TO-SIDER.csv')# encoding='utf-16') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #remaining_file = open('SideEffects_26SOC_count_in_line_remainig.csv','w')
    training_file = open('1208-0125-best-matching-Zhen_Name_CID_TO-SIDER-43CNS.csv','w')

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
            #currentCID_8_diget= currentCID[4:]
            #thisCID=currentCID_8_diget.lstrip('0')
            #print(thisCID)
            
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
    #remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

