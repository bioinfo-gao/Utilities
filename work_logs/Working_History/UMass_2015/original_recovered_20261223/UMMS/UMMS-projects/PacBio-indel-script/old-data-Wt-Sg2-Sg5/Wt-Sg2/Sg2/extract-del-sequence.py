import re
def main():
    
    sourcefile = open('Sg2_remaining_with_hyphen.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks)    
    del_file=open('del_profile.txt','w')
    reference_genome='ATGACCCAATTTCAGCGCAGTCAGATCACTTGCCTGCATCTCcATGCCTCGCTCAAGTAcCTCTTTTAAAACAACAGAATACTGTAATGTGTTAGTTGTCTAGagTCTGACATAAATTTTTAGAGGAGAAAAACCAAATgTAACATGTGTATTTTGATTGTTTCCTGAGAGGATCAAGACTGGAAACCACTGCATCCTGGGGATCCCATGTTTTTAACTCTCGATGGGAAGACGATGCCATTGGGCGGAGACTGTACCaTGTACCCCGTGTTTGTGAACGAGGCgGCGTATTATGAAAAGAAAGAAGCTTTTGCAAAGACAACTAAACTAACGCTCAATGCAAAAAGTATTCGCTGCTCTGTACATTAGAAATCACTTCTAGCTCACATCTTACACAGTGTCTTACaAATCCTGCTAGTTTGTAAGCTCC'.upper()     
    re_pattern=re.compile('C-*C-*A-*C-*T-*G-*C-*A-*T-*C-*C-*T-*G-*G-*G-*G-*A')
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]

        m= re.search(re_pattern, lines[2])
        if m!=None:
            target=m.group()
            sub1= re.search( 'T-*C-*C-*T',  target)
            sub2= re.search( 'C-*C-*T-*G',  target)
            sub3= re.search( 'C-*T-*G-*G',  target)
            sub4= re.search( 'T-*G-*G-*G',  target)
            sub5= re.search( 'G-*G-*G-*G',  target)
            sub6= re.search( 'G-*G-*G-*A',  target)
            core_positions=[]
            core_positions.append(m.start()+sub1.start())
            core_positions.append(m.start()+sub2.start())
            core_positions.append(m.start()+sub3.start())
            core_positions.append(m.start()+sub4.start())
            core_positions.append(m.start()+sub5.start())
            core_positions.append(m.start()+sub6.start())
            length_core_positions=len(core_positions)
            deletion_length=[0]*length_core_positions
            start_position=['']*length_core_positions

	    for j in range(length_core_positions):
                position=core_positions[j]  
                if lines[4][position]=='-':
	            print('There is an deletion========================')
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
            total_del_length=sum(start_length_dictionary.values())
            total_del_length_str=str(total_del_length)
            if total_del_length >=1: 
                start_list=sorted(start_length_dictionary.keys()) 
                del_regin_begin=start_list[0]
                last=start_list[-1]
                del_regin_end= last + (start_length_dictionary[last])
                hyphen_count=lines[2][del_regin_begin-8:del_regin_end+8].count('-')
                query_sequence=lines[2][del_regin_begin-8:del_regin_end+8].replace('-','')
                deletion_region_orignial_reference=re.search(query_sequence,reference_genome)
                orignal_deletion_start= deletion_region_orignial_reference.start()+8
                matched_length=len(deletion_region_orignial_reference.group())-16+hyphen_count
                del_file.write('>'+ block_name[i]+'\n')
                del_file.write('The insert start position and insert length is in query-control:'+ '\n')   
                for key in start_list:
                     del_file.write(str(key+1)+ '\t' + str(start_length_dictionary[key])+'\t')                
                del_file.write('\n'+'the total deletion length :'+'\n') 
		del_file.write(total_del_length_str)
                #del_file.write('======================= the hyphen counts is '+ str(hyphen_count))
		del_file.write('\n')
	        del_file.write('The deletion in genome starts at : '+ '\n'+str(orignal_deletion_start+1)+'\n' +'with length'+'\n'+ str(matched_length) +'\n') 
                del_file.write('The genome    is : \n'+deletion_region_orignial_reference.group()+'\n')
		del_file.write('The reference is : \n'+lines[2][del_regin_begin-8:del_regin_end+8]+'\n')
                del_file.write('The deletion  is : \n'+lines[4][del_regin_begin-8:del_regin_end+8]+'\n')
		del_file.write('The deletion sequence is: \n'+ reference_genome[orignal_deletion_start:orignal_deletion_start+matched_length]+'\n')  
                del_file.write('The deletion in reads is: \n'+ lines[4][del_regin_begin:del_regin_end]+'\n\n')
    del_file.close()    	

if __name__ == "__main__": main()
