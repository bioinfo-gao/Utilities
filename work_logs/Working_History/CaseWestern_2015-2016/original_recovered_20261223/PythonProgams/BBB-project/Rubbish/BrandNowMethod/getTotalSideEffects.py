#!/bin/python
import re,csv

def main(): 
    
    source_file = open('meddra_all_se.tsv') # source file
    lines = source_file.readlines() 
    out_file = open('drugSideEffects_count_remainig.csv','w')
    side_effects = []
    for line in lines:
        #line.strip()
        items  = line.split('\t')
        current_side_effect = items[-1].strip()
        side_effects.append(current_side_effect)
    side_effects_set= set(side_effects)		    
    side_effects_list = list(side_effects_set) 		    
    for item in side_effects_list:
        print(item)
        #    remaining_file.write(line +'\n')
         
    print(len(side_effects_list))

    source_file.close()
    out_file.close()
if __name__ == "__main__": main()

