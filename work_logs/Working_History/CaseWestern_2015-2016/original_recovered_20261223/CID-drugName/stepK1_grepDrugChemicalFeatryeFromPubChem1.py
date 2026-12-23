#!/bin/python
import re,csv

def main(): 

    Hao_2015_file = open('ALL-data-Singapore-Doniger-zhen-CID1-1-382.csv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    sourcefile = open('Compound_000000001_000025000.sdf')
    lines= sourcefile.readlines()
    length= len(lines)
    Hao_2015_map_file = open('ALL-data-Singapore-Doniger-zhen-Chemical-features-1-382.csv','w')

    matched_times = 0
    for j in range(rows2):
        info = lines2[j].strip()
        items  = info.split(',')
        CID=items[1].strip()
        found = False
        block =[] 
   
        for i in range(length):
            if found:
                block.append(lines[i])
                #if lines[i].strip() == "\$\$\$\$": break
                if lines[i].strip() == r"$$$$": break
            else:
                if '<PUBCHEM_COMPOUND_CID>' in lines[i] and lines[i+1].strip() == CID:
                    found = True
                    matched_times += 1
                    block.append(lines[i])
        print(matched_times)
        block_length=len(block)
        #print(block[1:100])
        
        MW=None
        TPSA=None
        XlogP3=None
        XlogP3_AA=None
        charge=None
        H_A=None
        H_D=None
        R_B=None
        complexity=None
        heavy_A=None
        component=None
 
        for k in range(block_length):
            #print(block[k])
            if '<PUBCHEM_MOLECULAR_WEIGHT>' in block[k]:
                MW=block[k+1].strip()
            if '<PUBCHEM_CACTVS_TPSA>' in block[k]:
                TPSA=block[k+1].strip()
            if '<PUBCHEM_XLOGP3>' in block[k]:
                XlogP3=block[k+1].strip()
            if '<PUBCHEM_XLOGP3_AA>' in block[k]:
                XlogP3_AA=block[k+1].strip()
            if '<PUBCHEM_TOTAL_CHARGE>' in block[k]:
                charge=block[k+1].strip()
            if '<PUBCHEM_CACTVS_HBOND_ACCEPTOR>' in block[k]:
                H_A=block[k+1].strip()
            if '<PUBCHEM_CACTVS_HBOND_DONOR>' in block[k]:
                H_D=block[k+1].strip()
            if '<PUBCHEM_CACTVS_ROTATABLE_BOND>' in block[k]:
                R_B=block[k+1].strip()
            if '<PUBCHEM_CACTVS_COMPLEXITY>' in block[k]:
                complexity=block[k+1].strip()
            if '<PUBCHEM_HEAVY_ATOM_COUNT>' in block[k]:
                heavy_A=block[k+1].strip()
            if '<PUBCHEM_COMPONENT_COUNT>' in block[k]:
                component=block[k+1].strip() 

        Hao_2015_map_file.write(','.join(items[0:5]) +\
                                ',' + str(MW) +\
                                ',' + str(TPSA) +\
                                ',' + str(XlogP3) +\
                                ',' + str(XlogP3_AA) +\
                                ',' + str(charge) +\
                                ',' + str(H_A) +\
                                ',' + str(H_D) +\
                                ',' + str(R_B) +\
                                ',' + str(complexity) +\
                                ',' + str(heavy_A) +\
                                ',' + str(component) +\
                                '\n')
        
    sourcefile.close()
    Hao_2015_file.close()
    Hao_2015_map_file.close()
if __name__ == "__main__": main()


