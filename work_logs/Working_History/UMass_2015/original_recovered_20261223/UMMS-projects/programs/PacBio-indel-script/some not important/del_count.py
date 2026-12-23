import re
def main():
    
    sourcefile = open('Sg2_del_profile.fasta') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    block_name=['']*len(data_blocks) 
    accumated_del=['']*len(data_blocks)    
    del_region_length=['']*len(data_blocks)    	
    simple_del_file=open('Sg2_simple_del_count.txt','w')
    complex_del_file=open('Sg2_complex_del_count.txt','w')
    reference_genome='ATGACCCAATTTCAGCGCAGTCAGATCACTTGCCTGCATCTCcATGCCTCGCTCAAGTAcCTCTTTTAAAACAACAGAATACTGTAATGTGTTAGTTGTCTAGagTCTGACATAAATTTTTAGAGGAGAAAAACCAAATgTAACATGTGTATTTTGATTGTTTCCTGAGAGGATCAAGACTGGAAACCACTGCATCCTGGGGATCCCATGTTTTTAACTCTCGATGGGAAGACGATGCCATTGGGCGGAGACTGTACCaTGTACCCCGTGTTTGTGAACGAGGCgGCGTATTATGAAAAGAAAGAAGCTTTTGCAAAGACAACTAAACTAACGCTCAATGCAAAAAGTATTCGCTGCTCTGTACATTAGAAATCACTTCTAGCTCACATCTTACACAGTGTCTTACaAATCCTGCTAGTTTGTAAGCTCC'.upper()     
    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        accumated_del[i]=lines[4]
        del_region_length[i]=lines[8]
        del_begin_index=int(lines[6])-1        
        del_end_index=del_begin_index+int(lines[8])        
        
        if accumated_del[i]==del_region_length[i]:
            simple_del_file.write('>'+ block_name[i]+'\n')
            simple_del_file.write('The deletion begins at : \n'+lines[6]+'\n' + 'with length'+'\n'+ lines[8]+'\n')
	    simple_del_file.write('The reference genome is : \n'+lines[10]+'\n')
            simple_del_file.write('The deletion region is  : \n'+lines[14]+'\n')
            simple_del_file.write('The deletion sequence is: \n'+ reference_genome[del_begin_index:del_end_index]+'\n\n')            

	if accumated_del[i]!=del_region_length[i]:
            complex_del_file.write('>'+ block_name[i]+'\n')
            complex_del_file.write('The deletion begins at : \n'+lines[6]+'\n' + 'with length'+'\n'+ lines[8]+'\n')
	    complex_del_file.write('The reference genome is : \n'+lines[10]+'\n')
            complex_del_file.write('The deletion region is  : \n'+lines[14]+'\n')
            complex_del_file.write('The deletion sequence is: \n'+ reference_genome[del_begin_index:del_end_index]+'\n\n')  
 
    simple_del_file.close()    
    complex_del_file.close() 	

if __name__ == "__main__": main()
