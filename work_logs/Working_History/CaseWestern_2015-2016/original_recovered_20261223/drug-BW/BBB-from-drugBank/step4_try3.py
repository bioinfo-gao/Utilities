import os,os.path,re
import urllib2
import time
#from bs4 import BeautifulSoup
def main():
    
    sourcefile = open('Remaning_Drug_and_CID_separated.csv') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
    re_pattern=re.compile('href="/drugs/DB')
     
    for i in range(1):#len(data)):
        drugInfo= data[i].split(',')
        drugName= drugInfo[2]
        #print(drugName)
        
        url=r"http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query"+drugName+"&searcher=drugs&button="
        page = urllib2.urlopen(url)
        page_content = page.read()  

        drugfile = 'drugtext'+str(i)+'.txt'
        output_file = open(drugfile,'w')
        output_file.write(str(html))
        output_file.close()
        time.sleep(6)
        #print(text)
        #    if soup.find(re_pattern) != None:
        #m=re.search(re_pattern, page_content)
        #if m != None: print(m)

if __name__ == "__main__": main()


