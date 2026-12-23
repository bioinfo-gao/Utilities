#!/bin/python
import re,csv,codecs

def main(): 
    
    input_file = open('2005-singapore-table3.tsv',encoding='utf-16') 
    #input_file = open('2002-Doniger-drugNamelist.txt') 
    lines2 = input_file.readlines() 
    rows2 = len(lines2)
    output_file = open('2005-singapore-CID.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip().split('\t')
        drugName = info[1].lower()
        drugName1= drugName.replace(' ', '')
        
        founded = False
        with open('../CID-Synonym-filtered') as sourcefile:
            for line in sourcefile:
                items  = line.split('\t')
                currentCID = items[0].strip()
                thisName=items[1].strip().lower()
                thisName1=thisName.replace(' ', '')

                if  thisName1  == drugName1:
                    founded = True
                    matched_times += 1
                    output_file.write(currentCID + '\t' + '\t'.join(info) +'\n')
                    break
            
            if founded == False:
                output_file.write('NONE' + '\t' + '\t'.join(info)  +'\n') 
        print(matched_times)
         
    input_file.close()
    output_file.close()
if __name__ == "__main__": main()
