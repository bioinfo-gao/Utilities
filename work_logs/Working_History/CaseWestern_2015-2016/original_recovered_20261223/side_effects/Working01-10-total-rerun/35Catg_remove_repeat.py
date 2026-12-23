#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('order-and-arranged-founded_side_effects_in_the_training_set.txt')
    output_file = open('order-and-arranged-founded_side_effects_in_the_training_set_no_repeat.txt', 'w')
    lines1 = sourcefile.readlines() 
    rows1 = len(lines1)
    items = [None] * rows1
    for j in range(rows1):
        line = lines1[j].strip()
        items[j]  = line.split('@')
        for v in range(len(items[j])):
            items[j][v].strip()
        item_set= set(items[j])     
        item_list=list(item_set)
        output_file.write('@'.join(item_list)+'\n')
    sourcefile.close()
    output_file.close()
if __name__ == "__main__": main()

