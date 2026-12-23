import re
def main():
    
    sourcefile = open('outputSg2_del_pure.txt') # source file 
    data=sourcefile.read()
    sourcefile.close()
    data_blocks=data.split('>')
    
    online_file=open('outputSg2_del_online.txt','w') 
    block_name=['']*len(data_blocks)    

    for i in range(1,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        online_file.write('>'+ block_name[i]+'\n')
        print('>'+ block_name[i]+'\n')
	
        qry_line=''
        for k in range(5,len(lines)):
            if  re.search('Query', lines[k]):
                lines[k]=lines[k].strip('Query') 
                lines[k]= ''.join(i for i in lines[k] if not i.isdigit())
                lines[k]=lines[k].strip() 
                qry_line+=(lines[k])
        print(qry_line)
        print(len(qry_line))
        online_file.write('The length of the Query is : '+ str(len(qry_line))+'\n')
        online_file.write(qry_line+'\n\n')
		
	sjt_line=''
        for k in range(5,len(lines)):
            if  re.search('Sbjct', lines[k]):
                lines[k]=lines[k].strip('Sbjct') 
                lines[k]= ''.join(i for i in lines[k] if not i.isdigit())
                lines[k]=lines[k].strip() 
                sjt_line+=(lines[k])
        print(sjt_line)
        print(len(sjt_line))
        online_file.write('The length of the Sbjct is : '+ str(len(sjt_line))+'\n')
        online_file.write(sjt_line+'\n\n')
	
    online_file.close()

if __name__ == "__main__": main()
