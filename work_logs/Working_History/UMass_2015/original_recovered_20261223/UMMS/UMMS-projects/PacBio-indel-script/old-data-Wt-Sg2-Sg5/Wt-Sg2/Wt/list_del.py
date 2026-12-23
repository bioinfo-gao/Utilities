import re
def main():
    
    sourcefile = open('del_profile.txt') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks) 
    accumated_del=['']*len(data_blocks)    
    del_region_length=['']*len(data_blocks)    	
    del_file=open('del_info.txt','w')
  
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        
        del_file.write(lines[6] + '\t' + lines[8]+'\t' +lines[16]+'\t'+lines[18]+'\n')

	
    del_file.close() 	

if __name__ == "__main__": main()
