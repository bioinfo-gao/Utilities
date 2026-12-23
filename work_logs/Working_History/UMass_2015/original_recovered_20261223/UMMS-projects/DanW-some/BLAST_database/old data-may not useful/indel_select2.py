import re

def main():
    
    sourcefile = open('output_test.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('\n\n\n')
    sourcefile.close()
    indel_file = open('output_test_indel.txt', 'w') # source file containing all fastq data 
#    print(data_blocks[100])
    
    for i in range(0,len(data_blocks)):
        paragraph=data_blockss[i]
        lines=paragraph.split()
        
        for i in range(0,len(lines)):
        paragraph=data_blockss[i]
        if re.match(' Score =   ', line):
	    summary_line=lines[i+1]
	    summary_list=summary_line.split()
	    if(summary_list[6][0]!='0'):
                indel_file.write(summary_list[6]+'\n')
#	        i=i+1
  		print(lines[i+4])            
    indel_file.close()
	 
#    remain_reads_file.writelines(remainlines)
#    remain_reads_file.close()
	
if __name__ == "__main__": main()
