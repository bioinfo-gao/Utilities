#!/bin/python
import re,csv

def main():

    sourcefile = open('useful-side-effects4.txt') # source file 
    #sourcefile = open('effects.csv') # source file 
    lines=sorted(sourcefile.readlines())
    outfile = open('useful-side-effects6.txt','w')
    #outfile = open('effects-ranked.csv','w')
    for line in lines:
        outfile.write(line)
    sourcefile.close()
    outfile.close()

if __name__ == "__main__": main()
