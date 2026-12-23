#!/bin/python
import re,csv

def main():

    #sourcefile = open('CNS-effect-file.txt', 'r+') # source file 
    #sourcefile = open('CNS-possible-effect-file.txt', 'r+') # source file 
    #sourcefile = open('CNS-Maybe-effect-file.txt', 'r+') # source file 
    sourcefile = open('CNS-A-little-effect-file.txt', 'r+') # source file
    lines=sorted(list(set(sourcefile.readlines())), key=lambda s: s.lower())
    #lines=lineList.sort() 
    #lines=sorted(list(lineSet), key=lambda s: s.lower())
    #lines=sorted(list(lineSet), key=lambda s: s.lower())
    sourcefile.seek(0, 0) 
    for line in lines:
        #print(line)
        sourcefile.write(line)
    sourcefile.close()
if __name__ == "__main__": main()
