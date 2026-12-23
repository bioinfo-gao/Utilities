import re
import csv
def main():
    
    #sourcefile = open('outputSg2_indel.txt') # source file a 
    sourcefile = open('outputSg5_indel.txt') # source file a 
    data=sourcefile.read()
    data_blocks=data.split('>')
    sourcefile.close()
    #name_file = open('outputSg2_repeated_times.txt', 'w') #  
    name_file = open('outputSg5_repeated_times.txt', 'w') #  
    block_name=['']*len(data_blocks)    
    name_repeated_No={}    
    #high_repeated_file = open('Sg2_repeated_indel.txt', 'w')
    high_repeated_file = open('Sg5_repeated_indel.txt', 'w')
    w = csv.writer(open("Sg5_indel_count.csv", "w"))    

    for i in range(0,len(data_blocks)):
        paragraph=data_blocks[i]
        lines=paragraph.split('\n')
        block_name[i]=lines[0]
        name_file.write(block_name[i]+'\n')            
    name_file.close()
    
    #name_file = open('outputSg2_repeated_times.txt', 'r') #  
    name_file = open('outputSg5_repeated_times.txt', 'r') #  
    names=name_file.readlines()
    for i in range(len(names)):
	if names[i] not in name_repeated_No:
	    name_repeated_No[names[i]]=1
	else:
	     name_repeated_No[names[i]]= name_repeated_No[names[i]]+1
    
    for key, value in name_repeated_No.items():
        print(key,value)
        if value >= 2:
            for i in range(0,len(data_blocks)):
                paragraph=data_blocks[i]
                lines=paragraph.split('\n')
                if key.strip()==lines[0].strip():
                    high_repeated_file.write('>'+paragraph)
                    break
    for key, val in  name_repeated_No.items():
        w.writerow([key, val])
    high_repeated_file.close()

if __name__ == "__main__": main()
