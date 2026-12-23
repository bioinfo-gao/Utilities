import re

def main():
    
    sourcefile = open('output_test.txt') # source file a 
    data=sourcefile.read()
#    delimer=()
    data_blocks=data.split('>')
    sourcefile.close()
    indel_file = open('output_test_indel.txt', 'w') # source file containing all fastq data 
    
    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        if len(lines)> 6:
            print("========================================")            
            if re.match(' Score =   ', lines[3]):
                summary_line=lines[4]
		summary_list=summary_line.split()
                if(summary_list[6][0]!='0'):
                    print(paragraph)            
    indel_file.close()
	 
if __name__ == "__main__": main()
