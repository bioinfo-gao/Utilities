#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('all-class-1-9.txt') # source file
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    training_drug_name_file = open('Training-drugName-completed-CID-corrected.tsv') # source file
    lines2 = training_drug_name_file.readlines() 
    rows2 = len(lines2)
    out_file = open('target_pathway_group.tsv','w')

    Target_category=[None]*rows1
    drugName=[None]*rows1
    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        drugName[j] = pieces[0].strip()
        print(drugName[j])
        found = False
        for i in range(rows1):
            lines1[i]=lines1[i].strip() 
            #print(lines1[i])
            if re.match("^[A-I]{1}<", lines1[i]):
                Target_category[i]=lines1[i][0]
            elif re.match("^[A-I]{1}[\d]{1}", lines1[i]):
                Target_category[i]=lines1[i][0:2]
            else:
                Target_category[i]= Target_category[i-1]

            if drugName[j].lower() == lines1[i].lower():
                found = True
                matched_times += 1
                out_file.write(drugName[j] +'\t'+Target_category[i][0] + '\t' +Target_category[i] +'\n')
                print(str(matched_times)+'===================================')
        if found == False:
            out_file.write(drugName[j] + '\t'+ 'N'+ '\t'+ 'NA' +'\n')
    print(matched_times)
         
    sourcefile.close()
    training_drug_name_file.close()
    out_file.close()
if __name__ == "__main__": main()

