#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('26SOC_grouping.tsv')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    #total_side_effects_file = open('drugIndication.tsv') 
    total_side_effects_file = open('From_step_14_Training_Indications.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('Indication_26SOC_count.tsv','w')
    matched_times = 0

    drug_indications = [None] * rows2
    drug_CID = [None] * rows2
    drug_name = [None] * rows2

    for i in range(rows2):
        info = lines2[i].strip()
        pieces  = info.split('\t')
        drug_name[i] = pieces[0].strip()
        drug_CID[i] = pieces[1].strip()
        drug_indications[i] = pieces[3:]
        for u in range(len(drug_indications[i])):
            drug_indications[i][u]  = drug_indications[i][u].strip()

    items = [None] * rows1
    PT_effects = [None] * rows1
    for j in range(rows1):
        line = lines1[j].strip()
        items[j]  = line.split('\t')
        PT_effects[j] = items[j][1:]
        for v in range(len(PT_effects[j])):
            PT_effects[j][v] = PT_effects[j][v].strip()
    
    for i in range(rows2):
        for m in range(len(drug_indications[i])):
            for j in range(rows1): 
                for n in range(len(PT_effects[j])):     
                    if drug_indications[i][m].lower()==PT_effects[j][n].lower():
                        matched_times += 1
                        output_file.write(drug_CID[i] + '\t'+ str(j)+'\t'+PT_effects[j][n] +'\n')
         
    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()

