import re

def main():
    
    #sourcefile = open('outputSg2_indel.txt') # source file a 
    sourcefile = open('outputSg5_indel.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('>')
    sourcefile.close()
    #indel_file = open('outputSg2_indel.txt', 'w') #  
    name_file = open('outputSg5_repeated.txt', 'w') #  
    block_name=[]    
 
    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name.append('>'+lines[0])
        name_file.write(block_name[i]+'\n')            
#        print("========================================")            
    name_file.close()
	 
if __name__ == "__main__": main()
