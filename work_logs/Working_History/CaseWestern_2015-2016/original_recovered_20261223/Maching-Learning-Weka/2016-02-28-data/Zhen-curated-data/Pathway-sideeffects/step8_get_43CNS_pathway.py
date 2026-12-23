#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('target_pathway_group.tsv')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('Sideffects_CNS_43_line_sorted-01-26.csv') 
    #total_side_effects_file = open('Sideffects_CNS_GI_Category_in_line_sorted_back.csv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('01-26-CNS_pathway.tsv','w')
    #output_file = open('CNS_GI_SOC_pathway.tsv','w')
    matched_times = 0

    #drug_pathway = [None] * rows2
    drug_names = [None] * rows2
    items = [None] * rows1
    pathway_drug_names = [None] * rows1
    
    for i in range(rows2):
        found = False
        info = lines2[i].strip()
        pieces  = info.split(',')
        drug_names[i] = pieces[0].strip()
        #drug_pathway[i] = pieces[1:]
        #for u in range(len(drug_pathway[i])):
        #    drug_pathway[i][u]  = drug_pathway[i][u].strip()
        for j in range(rows1):
            line = lines1[j].strip()
            items[j]  = line.split('\t')
            pathway_drug_names[j] = items[j][0].strip()
            if drug_names[i].lower() == pathway_drug_names[j].lower():
                matched_times += 1
                found = True
                if items[j][1] == 'N':
                    items[j][1] = 'M'
                if items[j][2] == 'NA':
                    items[j][2] = 'Miss'
                output_file.write('\t'.join(pieces) +'\t' + items[j][1] +'\t' + items[j][2]  + '\n')
                break
        #if found == False:
        #    output_file.write('\t'.join(pieces) +'\t' + 'M' +'\t' + 'Miss'  + '\n')         

    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()

