#!/bin/python
import re,csv

def main(): 
    
    sourcefile = open('ICD_SideEffects_count_2_in_line.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('ICD_SideEffects_count_in_line_sorted.tsv','w')

    Groups=[{'F01','F02','F03','F04','F05','F06','F07','F08','F09'},\
    {'F10','F11','F12','F13','F14','F15','F16','F17','F18','F19'},\
    {'F20','F21','F22','F23','F24','F25','F26','F27','F28','F29'},\
    {'F30','F31','F32','F33','F34','F35','F36','F37','F38','F39'},\
    {'F40','F41','F42','F43','F44','F45','F46','F47','F48'},\
    {'F50','F51','F52','F53','F54','F55','F56','F57','F58','F59'},\
    {'F60','F61','F62','F63','F64','F65','F66','F67','F68','F69'},\
    {'F70','F71','F72','F73','F74','F75','F76','F77','F78','F79'},\
    {'F80','F81','F82','F83','F84','F85','F86','F87','F88','F89'},\
    {'F90','F91','F92','F93','F94','F95','F96','F97','F98'},\
    {'F99'},\
    {'G01','G02','G03','G04','G05','G06','G07','G08','G09'},\
    {'G10','G11','G12','G13','G14'},\
    {'G20','G21','G22','G23','G24','G25','G26'},\
    {'G30','G31','G32'},\
    {'G35','G36','G37'},\
    {'G40','G41','G42','G43','G44','G45','G46','G47'},\
    {'G50','G51','G52','G53','G54','G55','G56','G57','G58','G59'},\
    {'G60','G61','G62','G63','G64','G65'},\
    {'G70','G71','G72','G73'},\
    {'G80','G81','G82','G83'},\
    {'G89','G90','G91','G92','G93','G94','G95','G96','G97','G98','G99'}]
    
    for line in lines:
        Category_effects = [0]*22
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        currentSideEffectMatch = infoList[1:]
        length = len(currentSideEffectMatch)
         
        for i in range(0,length,2):
            Category_symbol=currentSideEffectMatch[i] 
            for j in range(0,22):
                #Category_group = 'Group_'+str(j) 
                if  Category_symbol in Groups[j]:
                    Category_effects[j] =+1

        outfile.write(currentCID + '\t')
        outfile.write('\t'.join(str(x) for x in Category_effects)+'\n')

    sourcefile.close()
    outfile.close()
        
if __name__ == "__main__": main()
