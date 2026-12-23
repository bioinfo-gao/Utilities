import re
def main():
    
    sourcefile = open('Sg2_indel_mismatch_single_hit.txt') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    single_hit_fasta_file=open('Sg2_single_hit.fasta','w') 
    block_name=['']*len(data_blocks)    

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        single_hit_fasta_file.write('>'+ block_name[i]+'\n')
        print('>'+ block_name[i]+'\n')
	
        subparagraph=''
        for k in range(5,len(lines)):
            if  re.search('Sbjct', lines[k]):
                lines[k]=lines[k].strip('Sbjct') 
                lines[k]= ''.join(i for i in lines[k] if not i.isdigit())
                lines[k]=lines[k].replace('-','') 
                lines[k]=lines[k].strip() 
                subparagraph+=(lines[k])
        print(subparagraph)
        print(len(subparagraph))
        single_hit_fasta_file.write('The length of the DNA is : '+ str(len(subparagraph))+'\n')
        single_hit_fasta_file.write(subparagraph+'\n\n')
	
    single_hit_fasta_file.close()

if __name__ == "__main__": main()
