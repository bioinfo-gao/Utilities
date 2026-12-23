import re

def main():
    
    sourcefile = open('outputSg2.blast.txt') # source file a 
#    sourcefile = open('outputSg5.blast.txt') # source file a 
    data=sourcefile.read()
#    data_blocks=re.split(r'[\n\n\n]',data)
    data_blocks=re.split('>',data)
    sourcefile.close()
#    indel_file = open('output_test_indel.txt', 'w')  
    
    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        if len(lines)> 6:
            if re.match(' Score =   ', lines[3]):
                summary_line=lines[4]
		summary_list=summary_line.split()
                if(summary_list[6][0]!='0'):
                    print(paragraph)            
#    indel_file.close()
	 
if __name__ == "__main__": main()
