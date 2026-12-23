#!/bin/python
import re,csv

def main(): 
    
    #Hao_2015_file = open('2002-Doniger-CID_Name_map.tsv') # source file
    Hao_2015_file = open('1208--with-0125-Zhen-CID_Name_map-working2.csv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    #Hao_2015_map_file = open('2002-Doniger_Name_CID_TO-SIDER03-14.tsv','w')
    Hao_2015_map_file = open('gao-1208--0125-CID_Name_map-working2-3-14.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items1  = info.split(',')
        #print (items1)
        #if len(items1)<2:
        #    break
        CID=items1[0].strip()
        paper_drug_name=items1[1].strip()
        Permeability=items1[2]

        founded = False
        with open('../SIDER_Drug_CID_Name_SID.tsv') as sourcefile:
            for line in sourcefile:
                items=line.strip().split('\t')
                if len(items) > 1: 
                    currentCID = items[1].strip()
                    currentSID = items[2].strip()
                    prefered_drugName=items[0].strip()

                if CID and  currentCID == CID:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write( currentSID +'\t' + currentCID +'\t' + paper_drug_name +'\t'+ Permeability +'\n')
                    break
                
        print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

