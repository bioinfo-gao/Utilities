#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugIndication.tsv') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    
    training_drug_name_file = open('From_step_4_Training_SideEffects-Rank.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    
    out_file = open('From_step_14_Training_Indications.tsv','w')
    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID = pieces[1].strip()
        infoCID_8_diget = infoCID[4:]
        found = False
        for i in range(rows1):
            line = lines1[i].strip()
            items  = line.split('\t')
            currentCID = items[0].strip()
            currentCID_8_diget = currentCID[4:]
            #print(str(currentCID_8_diget)+'**************')
            if currentCID_8_diget == infoCID_8_diget:
                found = True
                matched_times += 1
                out_file.write('\t'.join(pieces[0:3]) + '\t'+'\t'.join(items[1:]) +'\n')
                print(str(matched_times)+'===================================')
                print(str(currentCID_8_diget)+'===================================')
                break
       
        if found == False:
             out_file.write('\t'.join(pieces[0:3]) + '\t'+'\t'.join(items[1:]) +'\n')
       
        print(matched_times)
         
    sourcefile.close()
    training_drug_name_file.close()
    out_file.close()
if __name__ == "__main__": main()

