import re
def main():
    
    sourcefile = open('Wt_pure_del.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    fasta_file=open('Wt_pure_del.fa','w')
   
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]

        fasta_file.write('>'+ lines[0]+'\n')
        fasta_file.write(lines[4]+'\n\n')
        
    fasta_file.close()
           
if __name__ == "__main__": main()
