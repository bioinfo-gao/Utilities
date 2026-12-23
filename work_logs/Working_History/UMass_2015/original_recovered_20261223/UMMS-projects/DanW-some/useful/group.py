import re
def main():
    
    sourcefile = open('Sg2_blast-pure.txt') # source file a 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    perfect_match_file=open('Sg2_perfect_match.txt','w') 
    indel_mismatch_contain_file=open('Sg2_indel_mismatch.txt','w') 
    block_name=['']*len(data_blocks)    

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[1]
        iden='Identities = 430/430 (100%)'
        if re.search('(100%)', lines[4]):
           print(lines[4])
           perfect_match_file.write('>'+paragraph)
        else:
           indel_mismatch_contain_file.write('>'+ paragraph)

    perfect_match_file.close() 
    indel_mismatch_contain_file.close()

if __name__ == "__main__": main()
