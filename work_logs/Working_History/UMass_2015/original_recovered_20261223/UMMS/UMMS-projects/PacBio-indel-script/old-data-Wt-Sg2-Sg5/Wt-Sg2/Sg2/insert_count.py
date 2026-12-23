#!/bin/python
import re
import numpy

def main():
    
    sourcefile = open('Sg2_insert_file.fasta') # source file containing insert seq 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')   
    block_name=['']*len(data_blocks)     
    accumulated_for_each_insertion_type={}
    
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
   
	insertion_type=lines[2]
	if insertion_type not in accumulated_for_each_insertion_type:
	    accumulated_for_each_insertion_type[insertion_type]=1
	else:
	    accumulated_for_each_insertion_type[insertion_type]+=1
        
    outfile = open( 'dict_insertion_type_count', 'w' )
    for key, value in accumulated_for_each_insertion_type.items():
          outfile.write( str(key) + '\t' + str(value) +'\n' )   
    outfile.close()
	
if __name__ == "__main__": main()

