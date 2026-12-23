#!/usr/bin/python3
# Use the seqence name in mapped to positive to search the sequence mapped to the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

import re

def main():
    namefile = open('output+name_only')
    searchfile = open('output-.psl')

    for ID in namefile.readlines():
        for line in searchfile.readlines():
            if re.search(ID, line):
                print(ID)
                print(line)

if __name__ == "__main__": main()


