#!/bin/python
import re,csv

def main():

    sourcefile = open('meddra_all_indications.tsv') # source file
    lines = sourcefile.readlines() 
    lastLine = lines[-1]
    outfile = open('drugIndication.tsv','w')
    earlierCID = None 
    indications = [] 
    for line in lines:
        infoList = line.strip().split('\t')
        currentCID = infoList[0] 
        if infoList[4].strip() == 'PT':
            currentIndication = infoList[6]
            if earlierCID == None or earlierCID == currentCID: 
                indications.append(currentIndication)
                if line == lastLine:
                    print(lastLine)
                    effectsSet = set(indications)
                    effectsList = list(effectsSet)
                    outfile.write(currentCID + '\t')
                    for item in effectsList:
                        outfile.write(item + '\t')
                    outfile.write('\n')
                    del indications[:] 
                    del indications 
            else:
                effectsSet = set(indications)
                effectsList = list(effectsSet)
                outfile.write(earlierCID + '\t')
                for item in effectsList:
                    outfile.write(item + '\t')
                outfile.write('\n')
                del indications[:]
                indications = []
                indications.append(currentIndication)
            earlierCID = infoList[0] 
    sourcefile.close()
    outfile.close()
if __name__ == "__main__": main()
