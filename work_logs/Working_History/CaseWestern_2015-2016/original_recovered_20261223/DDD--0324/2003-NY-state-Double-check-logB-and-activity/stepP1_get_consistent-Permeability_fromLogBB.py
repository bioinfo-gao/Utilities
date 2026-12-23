#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('2003-logB-2-marked-tab.tsv', ) # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('2003-logB-with-permeability.tsv','w')

    #matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items1  = info.split('\t')
        Name=items1[0].strip()
        logBB_1=float(items1[1].strip())
        logBB_2=float(items1[2].strip())

        #founded = False
        if logBB_1 > -1 and logBB_2 > -1 : 
            Permeability = 'Y'
        elif logBB_1 < -1 and logBB_2 < -1 : 
            Permeability = 'N'
        else : 
            Permeability= None
        if Permeability != None:
            Hao_2015_map_file.write(Name +'\t' + Permeability +'\n')
                
        #print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

