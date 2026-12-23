import re
def main():
    
    sourcefile = open('Sg2_insert.fasta_with_hyphen') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    fasta_file=open('Sg2_pure_insert.fa','w')
   
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        lines[6]=lines[6].replace('-','') 
        fasta_file.write('>'+ lines[0]+'\n')
        fasta_file.write(lines[6]+'\n\n')
        
    fasta_file.close()
           
if __name__ == "__main__": main()

