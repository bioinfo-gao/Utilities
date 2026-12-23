import re
def main():
    
    sourcefile = open('Sg2_single_hit.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    insert_file=open('Sg2_insert.fasta','w')
    no_change_file=open('Sg2_no_change.fasta','w')	
    point_change_file=open('Sg2_point_change.fasta','w')	
    other_file=open('Sg2_other.fasta','w') 
    block_name=['']*len(data_blocks)    

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        print('>'+ block_name[i]+'\n')
	
        if  re.search('CCTGGGGA', lines[2]) and  re.search('CCACTGCA', lines[2]):
            upstram_position=re.search('CCACTGCA',lines[2]).start()
            downstram_position=re.search('CCTGGGGA',lines[2]).start()
            distance=downstram_position-upstram_position-8
            if distance>1:
            	print(distance)
            	print(lines[2][upstram_position+7])
		
		insert_file.write('>'+ block_name[i]+'\n')
                insert_file.write('The total length is :' + str(len(lines[2])) +'\n')
                insert_file.write('The upstream ends at : '+ str(upstram_position+8) +'\n')
                insert_file.write('The downstream  begins at : '+ str(downstram_position+1)+'\n')
                insert_file.write('The insert length is : '+str(distance-1) +'\n')
                insert_file.write('The whole sequence is : \n'+ lines[2]+'\n\n')
	    elif distance==1 and lines[2][downstram_position-1]=='T':
	        DNA=lines[2]
	        print(DNA[downstram_position-1])
            	print(distance)
            	print(lines[2])
                no_change_file.write('>'+ paragraph)
	    else :
            	print(distance)
            	print(lines[2])
                point_change_file.write('>'+ paragraph)
		
        else:
            other_file.write('>'+ paragraph) 
			
    insert_file.close()
    no_change_file.close()
    point_change_file.close()	
    other_file.close() 
            
if __name__ == "__main__": main()
