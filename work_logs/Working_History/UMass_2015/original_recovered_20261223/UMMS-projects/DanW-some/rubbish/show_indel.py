import re

def main():
    
    sourcefile = open('Sg5_repeated_indel.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks)    
    sourcefile.close()
    demon_file = open('Sg5_repeated_demon.txt', 'w') #  

    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        demon_file.write('>'+block_name[i]+'\n')
		
	for k in range(0,len(lines)):
	    if re.search('Expect', lines[k]):
		pass
	    elif re.search('Identities', lines[k]):
		demon_file.write('++++++++++++++++++++  HIT  +++++++++++++++++++'+'\n')
	    elif re.search('-', lines[k]):
		demon_file.write(lines[k]+'\n')
        demon_file.write('==========================================='+'\n')
				
    demon_file.close()

if __name__ == "__main__": main()
