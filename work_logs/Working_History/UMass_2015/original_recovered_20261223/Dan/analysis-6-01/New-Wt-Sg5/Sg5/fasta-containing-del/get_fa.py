import re
def main():
    
    sourcefile = open('Sg5_pure_del.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    fasta_file=open('Sg5_pure_del.fa','w')
   
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        lines[4]=lines[4].replace('-','') 
        fasta_file.write('>'+ lines[0]+'\n')
        fasta_file.write(lines[4]+'\n\n')
        
    fasta_file.close()
           
if __name__ == "__main__": main()

