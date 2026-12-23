#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('CNS-list.txt')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    whole_side_effects_file = open('drugSideEffects_in_the_training_set.tsv') # source file
    lines2 = whole_side_effects_file.readlines() 
    rows2 = len(lines2)
    output_file1 = open('founded_side_effects_in_the_training_set.txt','w')
    output_file2 = open('Not_founded_side_effects_in_the_training_set.txt','w')
    matched_times = 0
    for i in range(rows1):
        line = lines1[i].strip()

        in_the_traing_data = False
        for j in range(rows2):
            info = lines2[j].strip()
            pieces  = info.split('\t')
            side_effects = pieces[1:]

            for k in side_effects:
                if re.match(line,k, re.I) :
                    in_the_traing_data = True
                    matched_times += 1
                    output_file1.write(line +'\n')
                    break
            print(matched_times)
            if in_the_traing_data == True:
                print(line + 'founded')
                break
        if in_the_traing_data == False:
                output_file2.write(line +'\n')
         
    sourcefile.close()
    whole_side_effects_file.close()
    output_file1.close()
    output_file2.close()
if __name__ == "__main__": main()

