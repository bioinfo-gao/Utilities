#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('ALL-data-Singapore-Doniger-zhen4.csv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    #Hao_2015_map_file = open('2002-Doniger_Name_CID_TO-SIDER03-14.tsv','w')
    Hao_2015_map_file = open('ALL-data-Singapore-Doniger-zhen-CID.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split(',')
        SID=items[0].strip()
        CID=SID.strip('CID').lstrip('1').lstrip('0')
        items[1]=CID
        #Permeability=items1[2]

        Hao_2015_map_file.write( '\t'.join(items)+'\n')
        
                
        #print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

