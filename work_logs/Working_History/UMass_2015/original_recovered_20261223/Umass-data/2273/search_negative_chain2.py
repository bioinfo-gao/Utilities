#!/usr/bin/python3
# Use the seqence name in mapped to positive to search the sequence mapped to the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

import re

def main():
    nfile = open('output+name_only')
    result = open('result-match2','w')
 
    for ID in nfile.readlines():
#        result.write('^^^^^^^^^^^^^^^^^^^^   \n')
#        result.write(ID)
       
        sfile = open('output-.psl')
        for line in sfile.readlines():
            
#            result.write(line)
            if re.search(ID, line):
                result.write(ID)
                result.write(line)
#            result.writeline('^^^^^^^^^^') 

        sfile.close()
    
    nfile.close()
    result.close()

if __name__ == "__main__": main()


