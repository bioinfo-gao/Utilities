#!/bin/python
import re,csv

def main():
    
    CNS_file = open('CNS-effect-file.txt') # source file
    side_list1 = CNS_file.readline().strip() 
    CNS_effects = side_list1.split(',')
    CNS_effects_trimmed=[]
    for item in CNS_effects:
        CNS_effects_trimmed.append(item.strip())
    print(CNS_effects_trimmed)
    possible_file = open('CNS-possible-effects-file.txt') # source file
    side_list2 = possible_file.readline().strip() 
    possible_effects = side_list2.split(',')
    possible_effects_trimmed=[]
    for item in CNS_effects:
        possible_effects_trimmed.append(item.strip())
    print(possible_effects_trimmed)
    
    sourcefile = open('drugSideEffects2.csv') # source file
    lines = sourcefile.readlines() 
    rows= len(lines)
    outfile = open('drugSideEffects_count.csv','w')
    sideEffects = [] 
    for i in range(0, rows, 2):
        currentCID = lines[i] 
        currentSideEffects = lines[i+1].strip().split(',')
        for effect in currentSideEffects:
            print(effect)
         
    sourcefile.close()
    outfile.close()
    
if __name__ == "__main__": main()
