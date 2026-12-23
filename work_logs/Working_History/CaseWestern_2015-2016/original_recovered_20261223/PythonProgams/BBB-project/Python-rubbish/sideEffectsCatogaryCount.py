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
    '''
    for i in CNS_effects_trimmed :
        print(i)
    print("==================")
    for i in possible_effects_trimmed:
        print(i)
    '''
    sourcefile = open('drugSideEffects2.csv') # source file
    lines = sourcefile.readlines() 
    outfile = open('drugSideEffects_count.csv','w')
    sideEffects = [] 
    for line in lines:
        infoList = line.strip().split(',')
        currentCID = infoList[0] 
        currentSideEffect = infoList[5]
        if earlierCID == None or earlierCID == currentCID: 
            sideEffects.append(currentSideEffect)
            if line == lastLine:
                print(lastLine)
                effectsSet = set(sideEffects)
                effectsList = list(effectsSet)
                outfile.write(currentCID + '\n')
                for item in effectsList:
                    outfile.write(item + ',')
                outfile.write('\n')
                del sideEffects[:] 
        else:
            effectsSet = set(sideEffects)
            effectsList = list(effectsSet)
            outfile.write(earlierCID + '\n')
            for item in effectsList:
                outfile.write(item + ',')
            outfile.write('\n')
            del sideEffects[:]
            sideEffects = []
            sideEffects.append(currentSideEffect)
        earlierCID = infoList[0] 
    sourcefile.close()
    outfile.close()
    
if __name__ == "__main__": main()
