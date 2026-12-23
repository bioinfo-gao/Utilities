#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('2015-Hao-CID_DrugName_map_working4-MapToSIDER.tsv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('Hao_drug_CID_to_sider1.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split('\t')
        CID=items[0].strip()
        
        founded = False
        with open('SIDER_Drug_short_CID_TEXT.txt') as sourcefile:
            for line in sourcefile:
                currentCID = line.strip()
                #prefered_drugName=items[1].strip()

                if currentCID == CID:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write( currentCID + '\t' + info +'\n')
                    break
        print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

