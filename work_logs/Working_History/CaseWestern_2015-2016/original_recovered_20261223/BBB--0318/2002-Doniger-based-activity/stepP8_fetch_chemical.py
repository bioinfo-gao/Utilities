#!/bin/python
import re,csv
#import codecs

def main(): 
    
    sourcefile = open('2002-total-oriniginal-paper-data.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    #training_drug_name_file = open('2002-Doniger_Name_CID_TO-SIDER.tsv')#, encoding='utf-16') 
    training_drug_name_file = open('2002-Doniger_Name_CID_TO-SIDER-remove-conflicts1.csv')#, encoding='utf-16') 
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    #remaining_file = open('SideEffects_26SOC_count_in_line_remainig.csv','w')
    training_file = open('2002-Doniger-chemical-only.csv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split(',')
        infoName = pieces[0].strip()

        founded = False
        for i in range(1,rows1):
            line = lines1[i].strip()
            items  = line.split(',')
            thisName = items[0].strip()
            #currentCID_8_diget= currentCID[4:]
            #thisName=currentCID_8_diget.lstrip('0')
            print(thisName)
            
            if thisName.lower() == infoName.lower():
                founded = True
                matched_times += 1
                training_file.write(','.join(pieces) + ','+','.join(items) +'\n')
                print(str(matched_times)+'===================================')
                #print(str(currentCID)+'===================================')
                break
        print(matched_times)
        if founded == False:
            training_file.write(pieces[1] + '\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    #remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

