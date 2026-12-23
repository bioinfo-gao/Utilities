#!/bin/python
import re,csv,codecs

def main(): 
    
    #Hao_2015_file = open('Zhen_drugSideEffects_trainig-no-nutrion-topical-1208.txt',encoding='utf-16') 
    Hao_2015_file = open('BBB-UN-bbb-total-drugs-list-0125.txt',encoding='utf-16') 
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('01-25-Zhen_CID_Name_map.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        drugName = info.lower()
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
                    Hao_2015_map_file.write(currentCID + '\t' + info +'\n')
                    break
            
            if founded == False:
                Hao_2015_map_file.write('NONE' + '\t' + info +'\n') 
        print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()
