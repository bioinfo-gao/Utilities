#!/bin/python
import re,csv

def main():

    sourcefile = open('./side_effects/CNS-effect-file.txt') # source file 
    items=sourcefile.readline().split(',')
    outfile = open('./side_effects/CNS-effect-file1.txt','w')
    totalEffects=[]
    for item in items:
        #print(item)
        totalEffects.append(item)
    for item in totalEffects:#, key=str.lower):
        outfile.write(item +'\n')
    sourcefile.close()
    outfile.close()
    
if __name__ == "__main__": main()
