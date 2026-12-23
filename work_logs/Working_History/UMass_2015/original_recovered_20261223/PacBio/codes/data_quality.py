import re

def main():
    
    sourcefile = open('sample.fastq') # source file containing all fastq data 
    lines=sourcefile.readlines()
    sourcefile.close()
    total_lines=len(lines)
    total_reads=total_lines//4
    accumulated_for_each_lenth={}
    
    for i in range(0,total_reads):
        seq_read=lines[4*i+1].strip()
#        ends=line[-9:-1]
	lenth_of_seq_read=str(len(seq_read))
	if lenth_of_seq_read not in accumulated_for_each_lenth:
	    accumulated_for_each_lenth[lenth_of_seq_read]=1
	else:
	    accumulated_for_each_lenth[lenth_of_seq_read]=accumulated_for_each_lenth[lenth_of_seq_read]+1
	print(accumulated_for_each_lenth)		
        quality_read=lines[4*i+3].strip()
        print(quality_read)
    reads_lenth_distribution = open('reads_lenth_distribution.txt', 'w')     
    reads_lenth_distribution.writelines(accumulated_for_each_lenth)	
    reads_lenth_distribution.close()
 
if __name__ == "__main__": main()
