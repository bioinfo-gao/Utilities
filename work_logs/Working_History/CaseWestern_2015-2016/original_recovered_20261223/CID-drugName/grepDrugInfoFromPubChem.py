#!/bin/python
import re,csv

def main(): 
   
    sourcefile = open('Compound_000000001_000025000.sdf')
    lines= sourcefile.readlines()
    length= len(lines)

    output_file = open('Compound_in_short_000000001_000025000.txt','w')

    for i in range(length):
        if '<PUBCHEM_COMPOUND_CID>' in lines[i]: # looks this one faster, 2nd: if re.search('<PUBCHEM_COMPOUND_CID>', line):
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_MOLECULAR_WEIGHT>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_CACTVS_TPSA>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_XLOGP3>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_XLOGP3_AA>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_TOTAL_CHARGE>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_CACTVS_HBOND_ACCEPTOR>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_CACTVS_HBOND_DONOR>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_CACTVS_ROTATABLE_BOND>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_CACTVS_COMPLEXITY>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_HEAVY_ATOM_COUNT>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
        if '<PUBCHEM_COMPONENT_COUNT>' in lines[i]:
            output_file.write(lines[i])
            output_file.write(lines[i+1])
         
    sourcefile.close()
    output_file.close()
if __name__ == "__main__": main()
