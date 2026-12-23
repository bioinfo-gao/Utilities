#!/usr/bin/python3
# Use the sequence name in mapped to positive chain to search the sequence mapped to 
# the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

import re

namelist=['fx', 'fsg2', 'fsg5', 'rx', 'rsg2', 'rsg5']
barcodelist=['gacttcag', 'gcttcaga', 'attcaggc', 'tggactca', 'agactctg', 'gactctag']

def main():    
    counter = 0    
    for barcode in barcodelist:
#                sfile = open('output-.psl') # source file containing all fastq data 
		result = open(str(name[counter])+str(barcodelist[counter])+'.fa','w')  # the output file containing fastq data containing certain barcode 
#               for line in sfile.readlines():  
#                      if re.search(ID, line):
#                             result.write(ID)  
#                             result.write(line)
        result.write(barcode)
        counter=counter+1 
#        sfile.close()
        result.close()

if __name__ == "__main__": main()
