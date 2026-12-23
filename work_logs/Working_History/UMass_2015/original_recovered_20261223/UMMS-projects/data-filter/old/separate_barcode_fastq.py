#!/usr/bin/python3
# author: Zhen Gao,  Email: zhen.gao@yahoo.com
# Use the barcodes to separate the reads into different groups 
# If certain barcode cannot be found in the begininig of a read, the coresponding reverser-complementary barcode is 
# searched in the end of the read, if found, the read is add to the corespongding barcode group. 
# if still cannot, the read would be thrown to the junk reads file  

import re

namelist=['fx', 'fsg2', 'fsg5', 'rx', 'rsg2', 'rsg5']
barcodelist=['gacttcag', 'gcttcaga', 'attcaggc', 'tggactca', 'agactctg', 'gactctag']
reverse_complementary_barcodelist=['tgagtcca', 'cagagtct', 'ctagagtc', 'ctgaagtc', 'tctgaagc', 'gcctgaat']

def main():    
 
    counter = 0    
    for barcode in barcodelist:
        
	result = open(str(namelist[counter])+'_'+str(barcodelist[counter])+'_'+'.fa','w') # the output file containing fastq data with certain barcode 
	result.write("The barcode is: ")
        result.write(barcodelist[counter])
	result.write("\n")
        result.write("The reverse complementary barcode is: ")
        result.write(reverse_complementary_barcodelist[counter])
	result.write("\n")
        
	sourcefile = open('reads_of_insert.fastq') # source file containing all fastq data 
        lines=sourcefile.readlines()
        remainlines=lines[:]
        sourcefile.close()
	
	line_number=0
	begin_matched=0
        end_matched=0
#        print (len(remainlines))

        for line in lines:
	    line_number=line_number+1
            ends=line[-9:-1]
            if re.match(barcodelist[counter], line, re.IGNORECASE):
		begin_matched=begin_matched+1
                result.writelines(lines[line_number-1:line_number+3])
		remainlines[line_number-1:line_number+3]=["\n","\n","\n","\n"]
            elif re.search(reverse_complementary_barcodelist[counter], ends, re.IGNORECASE):
		end_matched=end_matched+1
                result.writelines(lines[line_number-1:line_number+3])
		remainlines[line_number-1:line_number+3]=["\n","\n","\n","\n"]
        print(line_number) 
        result.close()
        print (len(remainlines))
	
        print("The barcode-" + barcodelist[counter] +" has total begin matching times: "+ str(begin_matched))	
	print("The reverse complementary barcode-" + barcodelist[counter] +" has total end matching times (without begin matching) : "+ str(end_matched))	
        
	counter=counter+1 
#        print (len(remainlines))

    remain_reads_file = open('remain_reads.fastq', 'w') # source file containing all fastq data 
    remain_reads_file.writelines(remainlines)
    remain_reads_file.close()
 
    junk_reads_file = open('jun_reads.fastq','w')
    junk_line_number=0
    for line in remainlines:
	junk_line_number=junk_line_number+1
        if re.search("\n", line):
	    pass
	else:
            junk_reads_file.write(line)

if __name__ == "__main__": main()
