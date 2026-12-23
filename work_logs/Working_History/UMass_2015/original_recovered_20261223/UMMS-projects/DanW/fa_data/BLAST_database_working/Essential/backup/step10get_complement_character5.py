import re
def main():
    
    sourcefile = open('outputSg2_del_online.txt') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    block_name=['']*len(data_blocks)    
    re_pattern=re.compile('C-*C-*A-*C-*T-*G-*C-*A-*T-*C-*C-*T-*G-*G-*G-*G-*A')

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        print('>'+ block_name[i]+'\n')

        m= re.search(re_pattern, lines[2])
        if m!=None:
            print('found')
            target=m.group()
            sub1= re.search( 'T-*C-*C-*',  target)
            sub2= re.search( 'C-*C-*T-*',  target)
            sub3= re.search( 'C-*T-*G-*G',  target)
            sub4= re.search( 'T-*G-*G-*',  target)
            sub5= re.search( 'G-*G-*G-*',  target)
            sub6= re.search( 'C-*C-*T-*',  target)
            core1_position=m.start()+sub1.start()
            core2_position=m.start()+sub2.start()
            core3_position=m.start()+sub3.start()
            core4_position=m.start()+sub4.start()
            core5_position=m.start()+sub5.start()
            core6_position=m.start()+sub6.start()
            print(core1_position)

            deletion_length=0  
            if lines[5][core1_position]=='-':
	        print('There is an delection')
                deletion_length += 1
                
                for k in range(core1_position-1,7,-1):
                    #backward_window=backward_seq[k-8:k]
                    if lines[5][k]=='-':
                	deletion_length += 1
                          backward_window_position=re.search(backward_window, line    s[2]).start()
                          deletion_file.write('>'+ block_name[i]+'\n')
                          deletion_file.write(lines[2]+'\n\n')
                          break
 
                if lines[5][core1_position]=='-']:
	            print('There is an delection')

            #if lines[5][core1_position]=='-' or lines[5][core2_position]=='-' or lines[5][core3_position]=='-'or lines[5][core4_position]=='-'or lines[5][core5_position]=='-' or lines[5][core6_position]=='-':
            #online_file.write('The length of the Sbjct is : '+ str(len(sjt_line))+'\n')
            #online_file.write(sjt_line+'\n\n')
        	
                '''
if __name__ == "__main__": main()
