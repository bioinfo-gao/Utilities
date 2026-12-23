#!/bin/python
import re,csv

def main(): 
    
 
    Hao_2015_file = open('E:\Dropbox\Drug-Final-02-23\drugSideEffects2.tsv') # source file
    lines2 = Hao_2015_file.readlines()
    rows2 = len(lines2)
    Hao_2015_map_file = open('E:\Dropbox\Drug-Final-02-23\drugSideEffects_with_short_CID.tsv','w')

    for j in range(rows2):
        info = lines2[j].strip()
        pieces  = info.split('\t')
        infoCID = pieces[0]
        infoCID=infoCID[3:]
        CIDlength=len(infoCID)
        for i in range(CIDlength):
            if infoCID[i]!=str(0):
                #continue'''
                #infoCID=infoCID[i:]
                print(infoCID[i:])
                break
        
        Hao_2015_map_file.write( infoCID + '\t' +'\t'.join(pieces) +'\n')
      
    Hao_2015_file.close()
  
if __name__ == "__main__": main()
