#!/bin/python
import re,csv
#import codecs

def main(): 
    
    sourcefile = open('used-drug-trainig-validation.csv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('TableS1-nervous-system-drugs-2.csv')#, encoding='utf-16') 
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    training_file = open('TableS1-nervous-system-drugs-with_CID.csv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split(',')
        infoName = pieces[0].strip()

        founded = False
        for i in range(1,rows1):
            line = lines1[i].strip()
            items  = line.split(',')
            CID = items[0].strip()
            thisName = items[1].strip()
            print(thisName)
            
            if thisName.lower() == infoName.lower():
                founded = True
                matched_times += 1
                training_file.write(CID + ','+infoName +'\n')
                print(str(matched_times)+'===================================')
                break
        print(matched_times)
        if founded == False:
            training_file.write(','+infoName +'\n')
         
    sourcefile.close()
    training_drug_name_file.close()
    training_file.close()
if __name__ == "__main__": main()

