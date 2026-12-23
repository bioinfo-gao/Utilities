#!/bin/python
import re,csv

def main():

    sourcefile = open('Drug-My_Progject/BBB-total-training-with-alias.csv') # source file 
    outfile = open( 'DrugName.csv','w')
    
    for line in  sourcefile:
        drugName=line.strip().split(',')
        length=(len(drugName))
        
        for drugs  in drugName:
              if not drugs: 
              print(drugName[i], end = '')
              #   del drugName[i]
        print() 
        #length=len(drugName)
        #print(drugName[:]) 
        #	type=lines[i].strip() '''
    sourcefile.close()
if __name__ == "__main__": main()
