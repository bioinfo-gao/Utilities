import os,os.path,re
import urllib#,urllib2
import time
import urllib.request


def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def main():
    '''
    sourcefile = open('Remaning_Drug_and_CID_separated.csv') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
    re_pattern=re.compile('href="/drugs/DB')
    '''
    for i in range(100):#len(data)):
        #drugInfo= data[i].split(',')
        #drugName= drugInfo[2] 
        #drugName.replace (" ", "+")
        #url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+drugName+"&searcher=drugs&button="
        url="http://www.google.com"
        wp = urllib.request.urlopen("http://goggle.com")
        pw = wp.read()
        html=(getHtml(url))
        drugfile = 'drugtext'+str(i)+'.html'
        with open(drugfile, 'w') as fid:
             fid.write(html)
        time.sleep(10)

if __name__ == "__main__": main()
