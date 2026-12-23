import re

def main():
    
    sourcefile = open('output_test.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('\n\n\n')
    sourcefile.close()
    indel_file = open('output_test_indel.txt', 'w') # source file containing all fastq data 
#    print(data_blocks[100])
    
    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
#  	print(paragraph)            
#  	print(len(lines))            
        if len(lines)> 5:        
            if re.match(' Score =   ', lines[3]) or re.match(' Score =   ', lines[0]):
  	        print(paragraph)            
    indel_file.close()
	 
#    remain_reads_file.writelines(remainlines)
#    remain_reads_file.close()
	
if __name__ == "__main__": main()
