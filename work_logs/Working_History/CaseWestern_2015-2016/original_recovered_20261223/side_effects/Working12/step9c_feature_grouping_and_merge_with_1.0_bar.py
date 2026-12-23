#!/bin/python
import re,csv,numpy

def main(): 
    
    sourcefile = open('drugSideEffects_43_category_trainig_manually_completed.csv') 
    lines = sourcefile.readlines() 
    rows1 = len(lines)
    output_file = open('11_drugSideEffects_trainig_grouped.csv','w')

    line = lines[1].strip()
    items  = line.split(',')
    item_count  = len(items)
    feature_vector  = [None]*(item_count-3)
    
    class_vector = []
    for j in range(3,item_count):
        feature_vector[j-3]  = []

    for i in range(rows1):
        line = lines[i].strip()
        items  = line.split(',')
        class_vector.append(items[2])
        for j in range(3,item_count):
            feature_vector[j-3].append(items[j])

    def groupMerge(*args):
        column=len(args)
        data_point_number = len(args[0])
        Merged_group = ['0']*data_point_number
        for i in range(column):
            for j in range(data_point_number):
                if str(args[i][j])==str(1):
                    Merged_group[j]=str(1)
        return Merged_group

    group1_4_5_13_14_15_20_22_31_42=groupMerge(feature_vector[1],feature_vector[4],feature_vector[5], feature_vector[13],\
    feature_vector[14], feature_vector[15], feature_vector[20], feature_vector[22], feature_vector[31], feature_vector[42])
    output_file.write('feature 1_4_5_13_14_15_20_22_31_42' + ',' + ','.join(group1_4_5_13_14_15_20_22_31_42[:]) +'\n')

    group2_9_16_28=groupMerge(feature_vector[2],feature_vector[9],feature_vector[16], feature_vector[28])
    output_file.write('feature 2_9_16_28' + ',' + ','.join(group2_9_16_28[:]) +'\n')

    output_file.write('feature 3' + ',' + ','.join(feature_vector[3][:]) +'\n')

    group6_39=groupMerge(feature_vector[6],feature_vector[39])
    output_file.write('feature 6_39' + ',' + ','.join(group6_39[:]) +'\n')

    group7_29=groupMerge(feature_vector[7],feature_vector[29])
    output_file.write('feature 7_29' + ',' + ','.join(group7_29[:]) +'\n')

    group23_25_33_37_41=groupMerge(feature_vector[23], feature_vector[25], feature_vector[33],feature_vector[37], feature_vector[41])
    output_file.write('feature 23_25_33_37_41' + ',' + ','.join(group23_25_33_37_41[:]) +'\n')

    output_file.write('feature 10' + ',' + ','.join(feature_vector[10][:]) +'\n')
    output_file.write('feature 17' + ',' + ','.join(feature_vector[17][:]) +'\n')

    group18_35=groupMerge(feature_vector[18], feature_vector[35])
    output_file.write('feature 18_35' + ',' + ','.join(group18_35[:]) +'\n')

    group19_34_36=groupMerge(feature_vector[19],feature_vector[34],feature_vector[36])
    output_file.write('feature 19_34_36' + ',' + ','.join(group19_34_36[:]) +'\n')

    output_file.write('feature 38' + ',' + ','.join(feature_vector[38][:]) +'\n')

    sourcefile.close()
    output_file.close()

if __name__ == "__main__": main()

