#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('Book2.csv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('Book2_Name_CID_TO-SIDER.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split(',')
        CID=items[0].strip()
        paper_drug_name=items[1].strip()
        #Permeability=items[2]

        founded = False
        with open('../SIDER_Drug_CID_Name_SID.tsv') as sourcefile:
            for line in sourcefile:
                items=line.strip().split('\t')
                if len(items) > 1: 
                    currentCID = items[1].strip()
                    currentSID = items[2].strip()
                    prefered_drugName=items[0].strip()

                if currentCID == CID:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write( paper_drug_name +'\t' +currentSID +'\t' +'\n')
                    break
                
        print(matched_times)
        if founded == False:
            Hao_2015_map_file.write( paper_drug_name +'\n')

         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

