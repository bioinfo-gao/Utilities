import re
def main():
    
    sourcefile = open('Sg2_single_hit.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    insert_file=open('Sg2_insert.fasta','w') 
    rm_insert_file=open('Sg2_rm_insert.fasta','w') 
    block_name=['']*len(data_blocks)    

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        print('>'+ block_name[i]+'\n')
	
        if  re.search('CCTGGGGA', lines[2]) and  re.search('ACCACTGC', lines[2]):
            upstram_position=re.search('ACCACTGC',lines[2]).start()
            downstram_position=re.search('CCTGGGGA',lines[2]).start()
            distance=downstram_position-upstram_position-8
            if distance>2:
            	print(distance)
            	print(lines[2])
                insert_file.write('>'+ block_name[i]+'\n')
                insert_file.write('The total length is :' + str(len(lines[2])) +'\n')
                insert_file.write('The upstream ends at : '+ str(upstram_position+9) +'\n')
                insert_file.write('The downstream  begins at : '+ str(downstram_position+1)+'\n')
                insert_file.write('The insert length is : '+str(distance-2) +'\n')
                insert_file.write('The whole sequence is : \n'+ lines[2]+'\n\n')
        ''' 
	elif  re.search('TCCCCAGG', lines[2]) and  re.search('GCAGTGGT', lines[2]):
            upstram_position=re.search('TCCCCAGG',lines[2]).start()
            downstram_position=re.search('GCAGTGGT',lines[2]).start()
            distance=downstram_position-upstram_position-8
            if distance>2:
            	print(distance)
            	print(lines[2])
                insert_file.write('>'+ block_name[i]+'\n')
                insert_file.write('The total length is :' + str(len(lines[2])) +'\n')
                insert_file.write('The upstream ends at : '+ str(upstram_position+9) +'\n')
                insert_file.write('The downstream  begins at : '+ str(downstram_position+1)+'\n')
                insert_file.write('The insert length is : '+str(distance-2) +'\n')
                insert_file.write('The whole sequence is : \n'+ lines[2]+'\n\n')
        '''
        else:
            rm_insert_file.write('>'+ paragraph) 
    insert_file.close()
    rm_insert_file.close() 
            
if __name__ == "__main__": main()
