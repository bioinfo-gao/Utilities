import re
def main():
    
    sourcefile = open('outputSg2_del_online.txt') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    block_name=['']*len(data_blocks)    
    re_pattern=re.compile('(C-*C-*A-*C-*T-*G-*C-*A-*)(T-*)(C-*)(C-*T-*G-*G-*G-*G-*A)')

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        print('>'+ block_name[i]+'\n')

        m= re.search(re_pattern, lines[2])
        if m!=None:
            print('found')
            print(m.start())
            #sub=m.group(0)
            #sub=m.group(1)
            #sub=m.group(2)
            #miniT_list=re.findall('T',sub) 
            #miniT_list=re.findall('T',sub).start() 
            print(m.group(0))
            print(m.group(2))
            print(m.group(3))
            #print(miniT_list[1])
        '''
        print(qry_line)
        print(len(qry_line))
        online_file.write('The length of the Query is : '+ str(len(qry_line))+'\n')
        online_file.write(qry_line+'\n\n')
		
	sjt_line=[5]
            if  re.search('Sbjct', lines[5]):
                lines[k]=lines[k].strip('Sbjct') 
                lines[k]= ''.join(i for i in lines[k] if not i.isdigit())
                lines[k]=lines[k].strip() 
                sjt_line+=(lines[k])
        print(sjt_line)
        print(len(sjt_line))
        online_file.write('The length of the Sbjct is : '+ str(len(sjt_line))+'\n')
        online_file.write(sjt_line+'\n\n')
        '''	

if __name__ == "__main__": main()
