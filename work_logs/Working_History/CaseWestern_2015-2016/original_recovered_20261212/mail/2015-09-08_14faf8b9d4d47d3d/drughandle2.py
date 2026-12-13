import os,os.path,re
import urllib,urllib2
from reportlab.lib.pagesizes import letter
from reportlab.platypus import SimpleDocTemplate, Image
from reportlab.platypus.paragraph import Paragraph
from reportlab.lib.styles import ParagraphStyle as PS

centered = PS(name = 'centered',
    fontSize = 25,
    leading = 16,
    alignment = 1,
    spaceAfter = 20)

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def main():
    
    sourcefile = open('drugName.txt') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
    doc= SimpleDocTemplate("image.pdf", pagesize=letter)
    parts = []

    for i in range(len(data)):
        drugName= data[i]
        drugString=b''+str(i+1) + '.' + '\t'+ data[i] +'\n'   
        parts.append(Paragraph(drugString,centered))
        
        url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+drugName+"&searcher=drugs&button="
        html=(getHtml(url))
        reg='href="(http://moldb.wishartlab.com/molecules/.*?\.png)"'
        img_re=re.compile(reg)
        imglist=re.findall(img_re, html)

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

if __name__ == "__main__": main()


