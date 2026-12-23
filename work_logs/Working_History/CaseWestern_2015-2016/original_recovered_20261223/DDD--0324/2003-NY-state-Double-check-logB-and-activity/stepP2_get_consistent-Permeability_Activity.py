#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('2003-NY-state-com-tab.tsv', ) # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('2003-NY-state-activity-permeability.tsv','w')

    #matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items1  = info.split('\t')
        Name=items1[0].strip()
        Permeability_1=items1[1].strip()
        Permeability_2=items1[2].strip()

        #founded = False
        if Permeability_1 == '1' and Permeability_2 == '1': 
            Permeability = 'Y'
        elif Permeability_1 == '0' and Permeability_2 == '0': 
            Permeability = 'N'
        else : 
            Permeability= None
        if Permeability != None:
            Hao_2015_map_file.write(Name +'\t' + Permeability +'\n')
                
        #print(matched_times)
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

