#!/bin/python
import re,csv

def main():

    #sourcefile = open('CNS-effect-file.txt', 'r+') # source file 
    #sourcefile = open('CNS-possible-effect-file.txt', 'r+') # source file 
    #sourcefile = open('CNS-Maybe-effect-file.txt', 'r+') # source file 
    sourcefile = open('CNS-A-little-effect-file.txt', 'r+') # source file
    lineSetList = list(set(sourcefile.readlines()))
    '''
    for line in lineSetList:
        print(line)
    '''
    lines=sorted(lineSetList, key=lambda s: s.lower())
    sourcefile.seek(0, 0) 
    for line in lines:
        if len(line.strip()) == 0:
            sourcefile.write(line)
    sourcefile.close()
if __name__ == "__main__": main()
