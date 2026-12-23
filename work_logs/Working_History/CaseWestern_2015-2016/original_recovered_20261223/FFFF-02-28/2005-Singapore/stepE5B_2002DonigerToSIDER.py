#!/bin/python
import re,csv,codecs

def main(): 
    
    Hao_2015_file = open('2005-singapore_Name_CID_TO-SIDER3-for-zhen.tsv',encoding='utf-16') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    output_map_file = open('2005-singapore_Name_CID_TO-SIDER3-for-zhen-2.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split('\t')
        CID=items[0].strip()
        paper_drug_name=items[1].strip()
        Permeability=items[3]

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
                    output_map_file.write( currentSID+ '\t'+ currentCID +'\t' + paper_drug_name +'\t' + Permeability +'\n')
                    break
             
            if founded == False:
                output_map_file.write( 'NONE' + '\t'+ currentCID + '\t'+ paper_drug_name +'\t' +  Permeability  +'\n')

        print(matched_times)
         
    Hao_2015_file.close()
    output_map_file.close()
if __name__ == "__main__": main()

