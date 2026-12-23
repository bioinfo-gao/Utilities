import re
def main():
    
    sourcefile = open('Sg2_single_hit_with_query_and_hyphen.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    insert_file=open('Sg2_insert_file.fasta','w')
    block_name=['']*len(data_blocks) 
   
    left_pattern=re.compile('C-*C-*A-*C-*T-*G-*C-*A')
    right_pattern=re.compile('C-*C-*T-*G-*G-*G-*G-*A')
   
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]

        m=re.search(left_pattern,lines[2])
        if m!=None:
            upstram_position=re.search(left_pattern,lines[2]).start()
            shift=(len(m.group()))-1
            left_end = upstram_position + shift

        n=re.search(right_pattern,lines[2])
        if n!=None:
            downstram_position=re.search(right_pattern,lines[2]).start()

        distance=downstram_position-left_end-1

        between_string =lines[2][left_end+1:downstram_position]
        hyphen_count= between_string.count('-')
        print(hyphen_count)
        
        if hyphen_count >=1:
            insert_file.write('>'+ block_name[i]+'\n')
            insert_file.write('The inserted sequence is(the T is included as reference) : \n'+ lines[4][left_end+1:downstram_position]+'\n\n')
        
    insert_file.close()
           
if __name__ == "__main__": main()
