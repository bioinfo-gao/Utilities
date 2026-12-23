#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('Drug_short_CID_TEXT.txt') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('drug_CID_Name_map_sider4.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        #pieces  = info.split('\t')
        #infoCID = pieces[0].strip()

        founded = False
        with open('CID-Synonym-filtered') as sourcefile:
            for line in sourcefile:
                items  = line.split('\t')
                currentCID = items[0].strip()
                prefered_drugName=items[1].strip()

                if currentCID == info:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write(prefered_drugName + '\t' + info +'\n')
                    break
        print(matched_times)
         
    #sourcefile.close()
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

