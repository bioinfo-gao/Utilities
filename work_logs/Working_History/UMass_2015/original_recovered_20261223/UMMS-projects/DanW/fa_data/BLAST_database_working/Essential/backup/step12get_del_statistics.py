import re
def main():
    
    sourcefile = open('Sg2_del_count_file.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks)    
    Specific_del_file=open('Sg2_Specific_del_file.fasta','w')

    re_pattern=re.compile('C-*C-*A-*C-*T-*G-*C-*A-*T-*C-*C-*T-*G-*G-*G-*G-*A')

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        gap_count=int(lines[2].strip())
        if gap_count>=1:
            print(lines[2])
            Specific_del_file.write('>'+ data_blocks[i])

    Specific_del_file.close()    	

    Specific_del_file=open('Sg2_Specific_del_file.fasta','w')
    in_data=Specific_del_file.read()
    Specific_del_file.close()    	
    in_data_blocks=in_data.split('>')
    block_name=['']*len(in_data_blocks)    

    total_read_contain_specific_del=len()
    total_reads=total_lines//4
    accumulated_for_each_lenth={}
    quality_for_each_lenth={}
    ave_quality_for_each_lenth={}
    ave_score_list=[]

if __name__ == "__main__": main()
