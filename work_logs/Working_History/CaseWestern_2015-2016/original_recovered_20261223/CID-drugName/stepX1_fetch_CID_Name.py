#!/bin/python
import re,csv

def main(): 
    
    Boniger_2002_file = open('2002-total-data.csv') # source file
    lines2 = Boniger_2002_file.readlines() 
    rows2 = len(lines2)
    Boniger_2002_map_file = open('2015-Hao-CID_DrugName_map.csv','w')

    matched_times = 0
    for j in range(1,rows2):
        info = lines2[j].strip()
        pieces  = info.split(',')
        drugName = pieces[0]

        founded = False
        with open('CID-Synonym-filtered') as sourcefile:
            for line in sourcefile:
                items  = line.split('\t')
                currentCID = items[0]
                prefered_drugName=items[1]

                if prefered_drugName == drugName:
                    founded = True
                    matched_times += 1
                    Boniger_2002_map_file.write( currentCID + ',' +','.join(pieces) +'\n')
                    break
        print(matched_times)
         
    Boniger_2002_file.close()
    Boniger_2002_map_file.close()
if __name__ == "__main__": main()

