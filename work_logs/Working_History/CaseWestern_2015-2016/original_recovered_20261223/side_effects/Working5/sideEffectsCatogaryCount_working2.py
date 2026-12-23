#!/bin/python
import re,csv

def main(): 
    
    CNS_file = open('CNS-effect-file.txt') # source file
    CNS_effects = CNS_file.readlines()
    CNS_effects_trimmed=[]
    for item in CNS_effects:
        CNS_effects_trimmed.append(item.strip())

    possible_file = open('CNS-possible-effect-file.txt') # source file
    possible_effects = possible_file.readlines()
    possible_effects_trimmed=[]
    for item in possible_effects:
        possible_effects_trimmed.append(item.strip())
    
    maybe_file = open('CNS-Maybe-effect-file.txt') # source file
    maybe_effects = maybe_file.readlines()
    maybe_effects_trimmed=[]
    for item in maybe_effects:
        maybe_effects_trimmed.append(item.strip())
    
    alittle_file = open('CNS-A-little-effect-file.txt') # source file
    alittle_effects = alittle_file.readlines()
    alittle_effects_trimmed=[]
    
    for item in alittle_effects:
        alittle_effects_trimmed.append(item.strip())
    
    sourcefile = open('drugSideEffects1.tsv') # source file
    lines = sourcefile.readlines() 
    rows= len(lines)
    outfile = open('drugSideEffects_count.csv','w')
    outfile.write('DrugID' + ',' + 'CNS_Effects_count' + ',' + 'possible_Effects_count' + ',' + 'Maybe_Effects_count' + ',' + 'Alittle_Effects_count' + '\n')
    for i in range(rows):
        CNS_Effects_count = 0
        possible_Effects_count = 0 
        maybe_Effects_count = 0 
        alittle_Effects_count = 0 
        line = lines[i].strip()
        items  = line.split('\t')
        currentCID = items[0]
        currentSideEffects = items[1:]
        for effect in currentSideEffects:
            if effect in CNS_effects_trimmed:
                CNS_Effects_count += 1
            if effect in possible_effects_trimmed:
                possible_Effects_count += 1
            if effect in maybe_effects_trimmed:
                maybe_Effects_count += 1
            if effect in alittle_effects_trimmed:
                alittle_Effects_count += 1
        print(i, CNS_Effects_count, possible_Effects_count, maybe_Effects_count, alittle_Effects_count)
        print("========================================")
        outfile.write(currentCID + ',' + str(CNS_Effects_count) + ',' + str(possible_Effects_count) + ',' + str(maybe_Effects_count) +','+ str(alittle_Effects_count) +'\n')
     
    CNS_file.close()
    possible_file.close()
    maybe_file.close()
    alittle_file.close()
    sourcefile.close()
    outfile.close()

if __name__ == "__main__": main()

