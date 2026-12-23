#!/usr/bin/python3
# Use the seqence name in mapped to positive to search the sequence mapped to the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

import re

def main():
    namefile = open('output+name_only')
    searchfile = open('output-.psl')
    result=open('result-match','w')
 
    for ID in namefile.readlines():
        result.write('^^^^^^^^^^^^^^^^^^^^   \n')
        result.write(ID)
        i=0
        for line in searchfile.readlines():
            i=i+1
            result.write(str(i).join("\n"))
#            print(line, file=result)
#            if re.search(ID, line):
#                result.writeline(ID)
#                result.writeline(line)
#            result.writeline('^^^^^^^^^^') 

    namefile.close()
    searchfile.close()
    result.close()

if __name__ == "__main__": main()


