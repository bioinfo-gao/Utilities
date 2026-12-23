import os,os.path,re
import urllib3 #,urllib2
from bs4 import BeautifulSoup
from stripogram import html2text

def getHtml(url):
    http_pool = urllib3.connection_from_url(url)
    r = http_pool.urlopen('GET',url)
    return r.data.decode('utf-8')

def main():
    
    sourcefile = open('Remaning_Drug_and_CID_separated.csv') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
    re_pattern=re.compile('href="/drugs/DB')
    for i in range(len(data)):
        drugInfo= data[i].split(',')
        drugName= drugInfo[2]
        #print(drugName)
        
        url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query"+drugName+"&searcher=drugs&button="
        html=(getHtml(url))
        text = html2text(html)
        m=re.search(re_pattern, text)
        if m!=None: print(m)

if __name__ == "__main__": main()


