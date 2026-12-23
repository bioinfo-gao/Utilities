#!/bin/python
import re,csv

def main():
    
    CNS_file = open('CNS-effect-file.txt') # source file
    side_list1 = CNS_file.readline().strip() 
    CNS_effects = side_list1.split(',')
    CNS_effects_trimmed=[]
    for item in CNS_effects:
        CNS_effects_trimmed.append(item.strip())
    for item in CNS_effects_trimmed:
        print(item)
    possible_file = open('CNS-possible-effects-file.txt') # source file
    side_list2 = possible_file.readline().strip() 
    possible_effects = side_list2.split(',')
    possible_effects_trimmed=[]
    for item in possible_effects:
        possible_effects_trimmed.append(item.strip())
    for item in possible_effects_trimmed:
        print(item)
    ''' 
    sourcefile = open('drugSideEffects2.csv') # source file
    lines = sourcefile.readlines() 
    rows= len(lines)
    outfile = open('drugSideEffects_count.csv','w')
    for i in range(0, rows, 2):
        CNS_Effects_count = 0
        possible_Effects_count = 0 
        currentCID = lines[i].strip()
        currentSideEffects = lines[i+1].strip().split(',')
        #print(currentSideEffects)
        for effect in currentSideEffects:
            if effect in CNS_effects_trimmed:
                CNS_Effects_count += 1
                print(i)
                print(CNS_Effects_count)
            if effect in possible_effects_trimmed:
                possible_Effects_count += 1
                print(i)
                print(possible_Effects_count)
        print("========================================")
        outfile.write(currentCID + ',' + str(CNS_Effects_count) + ',' + str(possible_Effects_count)+'\n')
    sourcefile.close()
    outfile.close()
    '''
if __name__ == "__main__": main()
