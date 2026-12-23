#!/bin/python
import re
import numpy

def main():
    
    sourcefile = open('H4sample.fastq.txt') # source file of fastq data 
    lines=sourcefile.readlines()
    sourcefile.close()
    total_lines=len(lines)
    total_reads=total_lines//4
    ave_quality_for_each_cycle={}
    std_for_each_cycle={}
    character_score=['']*151
    
	for i in range(0,total_reads):
        quality_read=lines[4*i+3].strip()
        total_score=0
		read_length=len(quality_read)
				
        for j in range(read_length):
            character_score[j] + = (ord(quality_read[j])-33)
        
        ave_quality_for_each_cycle=character_score/total_reads
	ave_score_list.append(ave_score)

        if lenth_of_seq_read not in std_for_each_cycle:
            std_for_each_cycle[lenth_of_seq_read]=[]
            ave_quality_for_each_cycle[lenth_of_seq_read]=None
	    std_for_each_cycle[lenth_of_seq_read].append(ave_score)
	else:
	    std_for_each_cycle[lenth_of_seq_read].append(ave_score)

    print(numpy.mean(ave_score_list))
    print(numpy.median(ave_score_list))

    for key in ave_quality_for_each_cycle:
        ave_quality_for_each_cycle[key]=numpy.mean(std_for_each_cycle[key])

    result = {}
    for key in (accumulated_for_each_lenth.viewkeys() | ave_quality_for_each_cycle.keys()):
        if key in accumulated_for_each_lenth: result.setdefault(key, []).append(accumulated_for_each_lenth[key])
        if key in ave_quality_for_each_cycle: result.setdefault(key, []).append(ave_quality_for_each_cycle[key])
   
    outfile = open( 'dict_length_and_score_.txt', 'w' )
    for key, value in  result.items():
          outfile.write( str(key) + '\t' + str(value[0]) + '\t' + str(value[1]) +'\n' )

if __name__ == "__main__": main()


