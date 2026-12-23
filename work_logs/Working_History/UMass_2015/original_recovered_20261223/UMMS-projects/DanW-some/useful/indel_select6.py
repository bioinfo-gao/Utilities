import re

def main():
    
    #sourcefile = open('outputSg2.blast.txt') # source file a 
    sourcefile = open('outputSg5.blast.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('>')
    sourcefile.close()
    #indel_file = open('outputSg2_indel.txt', 'w') #  
    indel_file = open('outputSg5_indel.txt', 'w') #  
    
    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        for i in range(len(lines)):
            if re.match(' Score =   ', lines[i]):
                summary_line=lines[i+1]
		summary_list=summary_line.split()
                if(summary_list[6][0]!='0'):
                   indel_file.write('>'+paragraph)            
#        print("========================================")            
    indel_file.close()
	 
if __name__ == "__main__": main()
