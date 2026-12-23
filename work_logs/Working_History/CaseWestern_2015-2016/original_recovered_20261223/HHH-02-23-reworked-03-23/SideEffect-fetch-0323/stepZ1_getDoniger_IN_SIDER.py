#!/bin/python
import re,csv
import codecs

def main(): 
    
    Hao_2015_file = open('2002-Doniger_Name_CID_TO-SIDER.tsv', encoding='utf-16') 
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('2002-Doniger-In-SIDER-for-traning.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        currentCID = pieces[0].strip()
        drugName = pieces[1].strip().lower()
        drugName1= drugName.replace(' ', '')
       
 
        founded = False
        with open('2002-Doniger-data-in-paper.csv') as sourcefile:
            for line in sourcefile:
                items  = line.split(',')
                thisName=items[0].strip().lower()
                thisName1=thisName.replace(' ', '')

                if  thisName1  == drugName1:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write(currentCID + '\t' + ('\t').join(items))
                    break
            
            if founded == False:
                Hao_2015_map_file.write('NONE' + '\t' +  ('\t').join(items)) 
        print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()
