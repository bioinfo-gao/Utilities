#!/bin/python

import re

def main():
    
    sourcefile = open('Sg5_del_count_file.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks) 

    outfile = open('Sg5_pure_del.fasta', 'w' )

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        gap_length=int(lines[2].strip())
	if gap_length >0:
            outfile.write('>'+ data_blocks[i])    
    outfile.close()

if __name__ == "__main__": main()

