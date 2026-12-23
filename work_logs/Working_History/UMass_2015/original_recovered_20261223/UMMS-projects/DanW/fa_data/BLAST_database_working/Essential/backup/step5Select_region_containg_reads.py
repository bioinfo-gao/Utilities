import re
def main():
    
    sourcefile = open('Sg2_single_hit.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    region_containing_file=open('Sg2_region_containing_file.fasta','w') 
    block_name=['']*len(data_blocks)    
    
    sequence_file = open('wt_ref_corrected_by_reads.fa') # reference sequence file 
    content=sequence_file.read()
    DNA=content.split()[1]
    sequence_file.close()
    forward_seq=DNA[195:]
    backward_seq=DNA[:194]
    print(forward_seq)
    print(backward_seq)

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        print('>'+ block_name[i]+'\n')
	
        for j in range(0,len(forward_seq)-11):
            forward_window=forward_seq[j:j+11]
            if  re.search(forward_window, lines[2]):
                forward_window_position=re.search(forward_window, lines[2]).start()
                
                for k in range(len(backward_seq),10,-1):
                    backward_window=backward_seq[k-11:k]
                    if  re.search(backward_window, lines[2]):
                        backward_window_position=re.search(backward_window, lines[2]).start()
                	region_containing_file.write('>'+ block_name[i]+'\n')
                        region_containing_file.write('The intact downstream anchor CCTGGGGAT board on '+'196'+'\n')
                        region_containing_file.write('The founded downstream anchor ' + forward_window + ' on '+str(forward_window_position+1)+'\n')
                        region_containing_file.write('The intact upstream CCACTGCA board on '+'194'+'\n')
                        region_containing_file.write('The founded upstream anchor ' + backward_window + ' on '+str(backward_window_position+8)+'\n')
                	region_containing_file.write('The total length is :' + str(len(lines[2])) +'\n')
                	region_containing_file.write('The whole sequence is : \n'+ lines[2]+'\n\n')
                        break
                  
                break
 
    region_containing_file.close()
            
if __name__ == "__main__": main()
