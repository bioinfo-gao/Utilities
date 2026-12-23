import re
def main():
    
    sourcefile = open('Bd1_remaining_with_hyphen.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks)    
    del_count_file=open('Bd1_del_count_file.fasta','w')

    re_pattern=re.compile('T-*G-*T-*T-*T-*G-*T-*G-*A-*A-*C-*G-*A-*G-*G-*C-*G')

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]

        m= re.search(re_pattern, lines[2])
        if m!=None:
            target=m.group()
            sub1= re.search( 'T-*T-*T-*G',  target)
            sub2= re.search( 'T-*T-*G-*T',  target)
            sub3= re.search( 'T-*G-*T-*G',  target)
            sub4= re.search( 'G-*T-*G-*A',  target)
            sub5= re.search( 'T-*G-*A-*A',  target)
            sub6= re.search( 'G-*A-*A-*C',  target)
            sub7= re.search( 'A-*A-*C-*G',  target)
            sub8= re.search( 'A-*C-*G-*A',  target)
            core_positions=[]
            core_positions.append(m.start()+sub1.start())
            core_positions.append(m.start()+sub2.start())
            core_positions.append(m.start()+sub3.start())
            core_positions.append(m.start()+sub4.start())
            core_positions.append(m.start()+sub5.start())
            core_positions.append(m.start()+sub6.start())
            core_positions.append(m.start()+sub7.start())
            core_positions.append(m.start()+sub8.start())
            length_core_positions=len(core_positions)
            deletion_length=[0]*length_core_positions
            start_position=['']*length_core_positions

	    for j in range(length_core_positions):
                position=core_positions[j]  
                if lines[4][position]=='-':
	            print('There is an delection========================')
                    deletion_length[j] += 1
            	    start_position[j]=position
                    for k in range(position-1,0,-1):
                        if lines[4][k]!='-':
                            break
                        deletion_length[j] += 1
            	        start_position[j] -= 1
                    for m in range(position+1,len(lines[4])):
                        if lines[4][m]!='-':
                            break
                        deletion_length[j] += 1
            start_keys = start_position
            length_values = deletion_length
            start_length_dictionary = dict(zip(start_keys, length_values))
            if '' in  start_length_dictionary:
                del(start_length_dictionary[''])
            print(start_length_dictionary)
            total_del_length=str(sum(start_length_dictionary.values()))
            print('The total indel length is : ' + total_del_length)
            
            del_count_file.write('>'+ block_name[i]+'\n')
            del_count_file.write('The total delection length is : \n' + total_del_length + '\n')
            del_count_file.write('The sequence is : \n'+lines[4]+'\n\n')
            
    del_count_file.close()    	

if __name__ == "__main__": main()
