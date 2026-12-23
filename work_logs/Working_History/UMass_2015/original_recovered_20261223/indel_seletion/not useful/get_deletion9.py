import re
def main():
    
    sourcefile = open('Sg2_other.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    deletion_file=open('Sg2_deletion.fasta','w') 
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
	
        for j in range(0,len(forward_seq)-8):
            forward_window=forward_seq[j:j+8]
            if  re.search(forward_window, lines[2]):
                forward_window_position=re.search(forward_window, lines[2]).start()
                
                for k in range(len(backward_seq),7,-1):
                    backward_window=backward_seq[k-8:k]
                    if  re.search(backward_window, lines[2]):
                        backward_window_position=re.search(backward_window, lines[2]).start()
                	deletion_file.write('>'+ block_name[i]+'\n')
                        print('The intact downstream anchor CCTGGGGAT board on '+'196')
                        print('The founded downstream anchor ' + forward_window + ' on '+str(forward_window_position+1))
                        #print(j+196)
                	#print(forward_window_position+1)
                	#print(forward_window)
                        print('The intact upstream CCACTGCA board on '+'194')
                        print('The founded upstream anchor ' + backward_window + ' on '+str(backward_window_position+8))
                        #print(k)
                        #print(backward_window_position+8)
                        #print(backward_window)
                        break
                  
                break
 
            '''
                deletion_file.write('The total length is :' + str(len(lines[2])) +'\n')
                deletion_file.write('The upstream ends at : '+ str(upstram_position+8) +'\n')
                deletion_file.write('The downstream  begins at : '+ str(downstram_position+1)+'\n')
                deletion_file.write('The insert length is : '+str(distance-2) +'\n')
                deletion_file.write('The whole sequence is : \n'+ lines[2]+'\n\n')
         
        else:
            rm_deletion_file.write('>'+ paragraph) 
        '''
    deletion_file.close()
            
if __name__ == "__main__": main()
