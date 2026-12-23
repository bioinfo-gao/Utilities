#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('order-and-arranged-founded_side_effects_in_the_training_set_no_repeat.txt')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('drugSideEffects1.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('drugSideEffects_35Category_count.tsv','w')
    matched_times = 0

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
    for j in range(rows1):
        line = lines1[j].strip()
        items[j]  = line.split('@')
        for v in range(len(items[j])):
            items[j][v] = items[j][v].strip()
    
    for i in range(rows2):
        for m in range(len(drug_side_effects[i])):
            for j in range(rows1): 
                for n in range(len(items[j])):     
                    #if re.search(str(drug_side_effects[i][m]), str(items[j][n]), re.I):
                    if drug_side_effects[i][m].lower()==items[j][n].lower():
                        matched_times += 1
                        output_file.write(drug_side_names[i] + '\t'+ str(j)+'\t'+items[j][n] +'\n')
                        print(str(matched_times)+'===================================')
         
    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()

