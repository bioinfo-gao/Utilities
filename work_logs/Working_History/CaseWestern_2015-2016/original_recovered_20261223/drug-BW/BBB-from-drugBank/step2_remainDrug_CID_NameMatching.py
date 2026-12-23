#!/bin/python
import re,csv

def main():

    sourcefile = open('drugSideEffects_remainig_prediction.csv') # source file 
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)

    matching_file = open('APP_Drug_CID-Name-separated.csv')
    drug_match_lines =  matching_file.readlines()
    rows = len(drug_match_lines)
    outfile = open('Remaning_Drug_and_CID_separated.csv','w')

    CID_and_info = [None] * rows1
    CID          = [None] * rows1
    Core_number  = [None] * rows1
    for j in range(rows1):
        CID_and_info[j] = lines1[j].strip().split(',')
        CID[j] = CID_and_info[j][0]
        Core_number[j] = CID[j][4:] 
        #print(str(CID[j])+'\n')

    CID_in_matching_file     =[None] * rows 
    drugName_in_matching_file=[None] * rows
    CID_Core_in_matching_file=[None] * rows
    for i in range(rows):
        info = drug_match_lines[i].strip()
        pieces  = info.split(',')
        CID_in_matching_file[i] = pieces[0].strip()
        drugName_in_matching_file[i] = pieces[1].strip()
        CID_Core_in_matching_file[i] = CID_in_matching_file[i][4:]

    for j in range(rows1):
        for i in range(rows):
            if Core_number[j] == CID_Core_in_matching_file[i]:
                outfile.write(str(j+1)+ ',' +CID_in_matching_file[i] +','+  drugName_in_matching_file[i] +','+','.join(CID_and_info[j][1:]) +'\n')

    matching_file.close()
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
