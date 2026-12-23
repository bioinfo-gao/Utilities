#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('drugSideEffects_count.csv') # source file
    training_drug_name_file = open('CID-drugName-separated.csv') # source file
    lines = sourcefile.readlines() 
    rows= len(lines)
    remaining_file = open('drugSideEffects_count_remainig.csv','w')
    training_file = open('drugSideEffects_count_trainig.csv','w')
    #outfile.write('DrugID' + ',' + 'CNS_Effects_count' + ',' + 'possible_Effects_count' + ',' + 'Maybe_Effects_count' + ',' + 'Alittle_Effects_count' + '\n')
    for i in range(1,rows):
        line = lines[i].strip()
        items  = line.split(',')
        currentCID_8_diget = items[0][4:]
        print(currentCID_8_diget)
        '''
        for line in training_drug_name_file:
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
        ''' 
    sourcefile.close()
    training_drug_name_file.close()
    remaining_file.close()
    training_file.close()
if __name__ == "__main__": main()

