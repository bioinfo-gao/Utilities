#!/bin/python
import re,csv

def main(): 
    
    Hao_2015_file = open('Zhen2_no-nutrion-topical.tsv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('Zhen2_no-nutrion-topical-formated.tsv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split('\t')
        CID=items[0].strip()
        cart=items[1].strip().split(',')
        Hao_2015_map_file.write( CID + '\t' + '\t'.join(cart) +'\n')
         
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()

