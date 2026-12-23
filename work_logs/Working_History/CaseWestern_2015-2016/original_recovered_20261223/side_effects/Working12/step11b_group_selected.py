#!/bin/python
import re,csv,numpy

def main(): 
    
    sourcefile = open('SideEffects_31_Categegory_completed.csv') 
    lines = sourcefile.readlines() 
    rows1 = len(lines)
    output_file = open('SideEffects_31_Categegory_completed_with_21_grouped.csv','w')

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

    output_file.write('order 5' + ',' + ','.join(feature_vector[5][:]) +'\n')
    output_file.write('order 6' + ',' + ','.join(feature_vector[6][:]) +'\n')
    output_file.write('order 10' + ',' + ','.join(feature_vector[10][:]) +'\n')
    output_file.write('order 26' + ',' + ','.join(feature_vector[26][:]) +'\n')
    output_file.write('order 28' + ',' + ','.join(feature_vector[28][:]) +'\n')
    output_file.write('order 30' + ',' + ','.join(feature_vector[30][:]) +'\n')

    group_4_27=groupMerge(feature_vector[4],feature_vector[27])
    output_file.write('group_4_27' + ',' + ','.join(group_4_27[:]) +'\n')
    group_9_19=groupMerge(feature_vector[9],feature_vector[19])
    output_file.write('group_9_19' + ',' + ','.join(group_9_19[:]) +'\n')
    group_11_23=groupMerge(feature_vector[11],feature_vector[23])
    output_file.write('group_11_23' + ',' + ','.join(group_11_23[:]) +'\n')
    group_16_25=groupMerge(feature_vector[16],feature_vector[25])
    output_file.write('group_16_25' + ',' + ','.join(group_16_25[:]) +'\n')

    group12_22_24=groupMerge(feature_vector[12],feature_vector[22],feature_vector[24])
    output_file.write('group_12_22_24' + ',' + ','.join(group12_22_24[:]) +'\n')

    group14_17_18_20=groupMerge(feature_vector[14],feature_vector[17],feature_vector[18],feature_vector[20])
    output_file.write('group_14_17_18_20' + ',' + ','.join(group14_17_18_20[:]) +'\n')

    #output_file.write('group1_2_3_7_8_13_15_21_29' + ',' + ','.join(group1_2_3_7_8_13_15_21_29[:]) +'\n')

    output_file.write('order 1' + ',' + ','.join(feature_vector[1][:]) +'\n')
    output_file.write('order 2' + ',' + ','.join(feature_vector[2][:]) +'\n')
    output_file.write('order 3' + ',' + ','.join(feature_vector[3][:]) +'\n')
    output_file.write('order 7' + ',' + ','.join(feature_vector[7][:]) +'\n')
    output_file.write('order 8' + ',' + ','.join(feature_vector[8][:]) +'\n')
    output_file.write('order 13' + ',' + ','.join(feature_vector[13][:]) +'\n')
    output_file.write('order 15' + ',' + ','.join(feature_vector[15][:]) +'\n')
    output_file.write('order 21' + ',' + ','.join(feature_vector[21][:]) +'\n')
    output_file.write('order 29' + ',' + ','.join(feature_vector[29][:]) +'\n')

    sourcefile.close()
    output_file.close()

if __name__ == "__main__": main()

