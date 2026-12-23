#!/bin/python
import re
import numpy

def main():
    
    sourcefile = open('H4sample.fastq.txt') # source file of fastq data 
    lines=sourcefile.readlines()
    sourcefile.close()
    total_lines=len(lines)
    total_reads=total_lines//4
    read_length=151
    ave_quality_for_each_cycle=[0.0]*read_length
#    std_for_each_cycle={}
    accumulated_character_score=[0]*151
    quality_for_each_lenth={}
    
    for i in range(0,total_reads):
        quality_read=lines[4*i+3].strip()
				
        for j in range(read_length):
            character_score =(ord(quality_read[j])-33)
            accumlated_character_score[j] += (character_score-33)
            if j not in quality_for_each_lenth:
                quality_for_each_lenth[j]=[]
	        quality_for_each_lenth[j].append(character_score)
	    else:
	        quality_for_each_lenth[j].append(character_score)

    print(character_score)
        
    for k in range(read_length):
        ave_quality_for_each_cycle[k]=float(character_score[k])/total_reads
    print(ave_quality_for_each_cycle)#[k])

if __name__ == "__main__": main()


