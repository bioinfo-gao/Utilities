#!/bin/python
import re,csv

def main(): 
    
    #lines1 = sourcefile.readlines() 
    #rows1 = len(lines1)
    Hao_2015_file = open('drugSideEffects_with_short_CID.tsv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('drugSideEffects_CID_DrugName_map.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID = pieces[0].strip()

        founded = False
        with open('CID-Synonym-filtered') as sourcefile:
            for line in sourcefile:
                items  = line.split('\t')
                currentCID = items[0].strip()
                prefered_drugName=items[1]

                if currentCID == infoCID:
                    founded = True
                    matched_times += 1
                    Hao_2015_map_file.write( prefered_drugName + '\t' +'\t'.join(pieces) +'\n')
                    break
        print(matched_times)
         
    #sourcefile.close()
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

