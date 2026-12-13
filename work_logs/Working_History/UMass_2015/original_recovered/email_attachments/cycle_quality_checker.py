#!/bin/python
#Author Zhen Gao (Email: zhen.gao@yahoo.com) 
#Create-Date:05-28-2015

import re
import numpy

def main():
    
    sourcefile = open('H4sample.fastq.txt') # source file of fastq data 
    lines=sourcefile.readlines()
    sourcefile.close()
    total_lines=len(lines)
    total_reads=total_lines//4
    read_length=151
    quality_for_each_cycle={} # hold the raw quality for each cycle
    ave_quality_for_each_cycle={} # hold the average of  quality for each cycle
    std_for_each_cycle={} # hold the std for each cycle
    character_score=[0]*read_length
    
    for i in range(0,total_reads):
        quality_read=lines[4*i+3].strip()
				
        for j in range(read_length):
            char_score =(ord(quality_read[j])-33) # get the phred33 q-scores
            if j not in quality_for_each_cycle:
                quality_for_each_cycle[j]=[]
	        quality_for_each_cycle[j].append(char_score)
            else:
	        quality_for_each_cycle[j].append(char_score)

    for k in range(read_length):
        ave_quality_for_each_cycle[k]=round(numpy.mean(quality_for_each_cycle[k]),3) # get the mean
        std_for_each_cycle[k]=round(numpy.std(quality_for_each_cycle[k]),3) # get the std

    result = {}
    for key in (ave_quality_for_each_cycle.viewkeys() | std_for_each_cycle.keys()):
        if key in ave_quality_for_each_cycle: result.setdefault(key, []).append(ave_quality_for_each_cycle[key])
        if key in std_for_each_cycle: result.setdefault(key, []).append(std_for_each_cycle[key])
   
    outfile = open( 'cycle_quality_std.txt', 'w' )
    outfile.write("Cycle" + '\t' + "Ave" + '\t' + "Stdev" +'\n' )
    for key, value in  result.items():
          outfile.write(str(key+1) + '\t' + str(value[0]) + '\t' + str(value[1]) +'\n' )
if __name__ == "__main__": main()
