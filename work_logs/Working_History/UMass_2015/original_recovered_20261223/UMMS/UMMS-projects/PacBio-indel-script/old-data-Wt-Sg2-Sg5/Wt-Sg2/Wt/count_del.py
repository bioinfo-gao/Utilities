#!/bin/python
import re
import numpy

def main():
    
    sourcefile = open('Sorted_del_info.txt') # source file 
    lines=sourcefile.readlines()
    sourcefile.close()
    total_lines=len(lines)
    accumulated_for_each_type={}
    outfile = open( 'Counted_del_info.txt','w')
    
    for i in range(0,total_lines):
	type=lines[i].strip()
	if type not in accumulated_for_each_type:
	    accumulated_for_each_type[type]=1
	else:
	    accumulated_for_each_type[type]+=1
    
    for key, value in  accumulated_for_each_type.items():
          outfile.write( str(value) +'\t' + key + '\n')
		  
    outfile.close()

if __name__ == "__main__": main()

