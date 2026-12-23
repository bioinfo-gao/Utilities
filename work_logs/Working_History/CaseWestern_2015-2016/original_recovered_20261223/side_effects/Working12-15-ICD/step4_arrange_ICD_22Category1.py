#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('Tabular-CNS-only-3.txt')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('drugSideEffects1.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('ICD_SideEffects_count_2.tsv','w')
    matched_times = 0

    line=[None]*rows1
    ICD_category=[None]*rows1
    for j in range(rows1): 
        line[j] = lines1[j].strip()
        if re.match("^[F-G]{1}[\d]{2}", line[j]):
            items=line[j].split()
            ICD_category[j]=items[0][0:3]
            line[j]=' '.join(items[1:])
        elif re.match("Includes:", line[j]):
            ICD_category[j]= ICD_category[j-1]
            items=line[j].split(':')
            items[1]=items[1].strip()
            line[j]=' '.join(items[1:])
        else:
            ICD_category[j]= ICD_category[j-1]
        #print(ICD_category[j], line[j])     
                    
    drug_side_effects = [None] * rows2
    drug_side_names = [None] * rows2
    for i in range(rows2):
        info = lines2[i].strip()
        pieces  = info.split('\t')
        drug_side_names[i] = pieces[0].strip()
        drug_side_effects[i] = pieces[1:]
        for u in range(len(drug_side_effects[i])):
            drug_side_effects[i][u]  = drug_side_effects[i][u].strip()
    
    for i in range(rows2):
        for m in range(len(drug_side_effects[i])):
            for j in range(rows1): 
                #if drug_side_effects[i][m].lower()==line[j].lower():
                #if re.match(drug_side_effects[i][m].lower(), line[j].lower()):
                if drug_side_effects[i][m].lower() in line[j].lower():
                    #matched_times += 1
                    #output_file.write(drug_side_names[i] + '\t'+ ICD_category[j] +'\t'+line[j] +'\n')
                    output_file.write(drug_side_names[i] + '\t'+ ICD_category[j] +'\t'+drug_side_effects[i][m] +'\n')
                    #print(matched_times)
                    break

    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()
