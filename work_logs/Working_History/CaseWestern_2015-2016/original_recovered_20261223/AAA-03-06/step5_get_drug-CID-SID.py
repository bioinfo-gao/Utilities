#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('SIDER_Drug_CID_Name.tsv')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    total_side_effects_file = open('CID-SID-map.tsv') 
    lines2 = total_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file = open('SIDER_Drug_CID_Name_SID.tsv','w')

    for j in range(rows1):
        matched = False
        line = lines1[j].strip()
        items  = line.split('\t')
        if len(items)>1:
            CID = items[1]
            for i in range(rows2):
                sline = lines2[i].strip()
                sitems  = sline.split('\t')
                l_SID = sitems[0]
                l_CID = sitems[1].strip('CID')
                this_CID = l_CID.lstrip('0')
                if CID==this_CID:
                    matched = True
                    output_file.write(line+'\t'+l_SID+'\n')
                    break
        #if matched == False:
        #    no_match_string= ('\t'+ str(0)) * 43 
        #    output_file.write(SID + no_match_string + '\n')
       
    sourcefile.close()
    total_side_effects_file.close()
    output_file.close()
if __name__ == "__main__": main()

