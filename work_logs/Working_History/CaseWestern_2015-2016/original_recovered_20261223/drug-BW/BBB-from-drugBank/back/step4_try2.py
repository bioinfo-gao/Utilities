import os,os.path,re
import urllib3 #,urllib2
#from bs4 import BeautifulSoup
#from stripogram import html2text
def getHtml(url):
    http = urllib3.PoolManager()    
    html = http.request('GET', url)
    #return html.data
    return html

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
        #soup = BeautifulSoup(html)
        #text=soup.get_text()
        #text = html2text(html)
        drugfile = 'drugtext'+str(i)+'.txt'
        output_file = open(drugfile,'w')
        output_file.write(str(html))
        output_file.close()
        #print(text)
        #    if soup.find(re_pattern) != None:
        #    m=soup.find(re_pattern)
        #    if m != None:
        #m=re.search(re_pattern, text)
        #if m!=None: print(m)
        #reg='href="(http://moldb.wishartlab.com/molecules/.*?\.png)"'
        #img_re=re.compile(reg)
        #imglist=re.findall(img_re, html)
        '''
        x=0	
        for imgurl in imglist:
            figureName= drugName+'%s.png' % x
            urllib.urlretrieve(imgurl,figureName)
            if os.path.isfile(figureName):
                try:
                    parts.append(Image(figureName,width=100,height=100))
                except (IOError, RuntimeError, TypeError, NameError):
                    pass
            x +=1
        print(str(i) + 'done')
      
    doc.build(parts)
        '''
if __name__ == "__main__": main()


