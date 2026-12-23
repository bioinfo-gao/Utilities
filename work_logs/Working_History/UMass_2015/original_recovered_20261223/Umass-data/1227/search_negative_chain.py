#!/usr/bin/python3
# Use the seqence name in mapped to positive to search the sequence mapped to the negative chain
# That means the sequence has a loop fold back structure  
# author: Zhen Gao 

def main():
    fh = open('output+name_only')
    for ID in fh.readlines():
        print(ID)

if __name__ == "__main__": main()
