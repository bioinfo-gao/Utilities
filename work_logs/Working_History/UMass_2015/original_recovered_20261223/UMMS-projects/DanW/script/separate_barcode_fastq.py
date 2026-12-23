#!/usr/bin/python3
# Use the sequence name in mapped to positive chain to search the sequence mapped to 
# the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

import re

namelist=['fx', 'fsg2', 'fsg5', 'rx', 'rsg2', 'rsg5']
barcodelist=['gacttcag', 'gcttcaga', 'attcaggc', 'tggactca', 'agactctg', 'gactctag']
reverse_complementary_barcodelist=['tgagtcca', 'cagagtct', 'ctagagtc', 'ctgaagtc', 'tctgaagc', 'gcctgaat']

def main():    
    counter = 0    
    for barcode in barcodelist:
        
	sourcefile = open('reads_of_insert.fastq') # source file containing all fastq data 
	result = open(str(namelist[counter])+'_'+str(barcodelist[counter])+'_'+'.fa','w') # the output file containing fastq data with certain barcode 
        
	result.write("The barcode is: ")
        result.write(barcodelist[counter])
	result.write("\n")
        result.write("The reverse complementary barcode is: ")
        result.write(reverse_complementary_barcodelist[counter])
	result.write("\n")
        
        for line in sourcefile.readlines():
	    pass	  
#                      if re.search(ID, line):
#                             result.write(ID)  
#                             result.write(line)
        counter=counter+1 
        sourcefile.close()
        result.close()

if __name__ == "__main__": main()
