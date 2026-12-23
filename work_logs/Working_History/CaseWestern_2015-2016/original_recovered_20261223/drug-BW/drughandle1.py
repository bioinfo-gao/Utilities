import re
def main():
    
    sourcefile = open('drugName.txt') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
#    print data[0]    
    outfile=open('drugNameWithFigure','w') 

    for i in range(len(data)):
        outfile.write( str(i+1) + '\t'+ data[i]+'\n')
	
    outfile.close()
if __name__ == "__main__": main()
