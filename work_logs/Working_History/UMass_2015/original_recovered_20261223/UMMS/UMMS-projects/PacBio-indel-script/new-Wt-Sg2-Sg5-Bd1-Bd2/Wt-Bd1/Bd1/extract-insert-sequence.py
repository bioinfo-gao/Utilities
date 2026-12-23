import re
def main():
    
    sourcefile = open('Bd1_single_hit_with_query_and_hyphen.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    insert_file=open('Bd1_insert_file.fasta','w')
    block_name=['']*len(data_blocks) 
   
    left_pattern=re.compile('T-*A-*C-*C-*C-*C-*G-*T')
    right_pattern=re.compile('T-*T-*T-*G-*T-*G-*A-*A')
   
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
            insert_file.write('The inserted sequence is(the G is included as reference) : \n'+ lines[4][left_end+1:downstram_position]+'\n\n')
        
    insert_file.close()
           
if __name__ == "__main__": main()
