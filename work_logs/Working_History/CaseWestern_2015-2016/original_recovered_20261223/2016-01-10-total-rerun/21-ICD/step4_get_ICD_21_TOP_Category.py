#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('ICD10_DX_Codes1.tsv')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('drugSideEffects1.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('21_TOP_ICD_SideEffects_count.tsv','w')
    matched_times = 0
    print(rows1)
    
    drug_side_effects = [None] * rows2
    drug_side_names = [None] * rows2
    for i in range(rows2):
        info = lines2[i].strip()
        pieces  = info.split('\t')
        drug_side_names[i] = pieces[0].strip()
        drug_side_effects[i] = pieces[1:]
        for u in range(len(drug_side_effects[i])):
            drug_side_effects[i][u]  = drug_side_effects[i][u].strip()
    
    items = [None] * rows1
    PT_effects = [None] * rows1
    for j in range(rows1):
        line = lines1[j].strip()
        items[j]  = line.split('\t')
        PT_effects[j] = items[j][1]
        PT_effects[j] = PT_effects[j].strip()
    
    for i in range(rows2):
        for m in range(len(drug_side_effects[i])):
            for j in range(rows1): 
                if drug_side_effects[i][m].lower()==PT_effects[j].lower():
                    matched_times += 1
                    output_file.write(drug_side_names[i] + '\t'+ items[j][0]+'\t'+ drug_side_effects[i][m] +'\n')
                    break
          
    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main() 
