import re
import urllib

import matplotlib.backends.backend_pdf

name='adenosine'
#name='estradiol'
def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def getImg(html):
    reg='href="(http://moldb.wishartlab.com/molecules/.*?\.png)"'
    img_re=re.compile(reg)
    imglist=re.findall(img_re, html)

    x=0
    pdf = matplotlib.backends.backend_pdf.PdfPages("output.pdf")
    for imgurl in imglist:
        figureName= name+'%s.png' % x
        urllib.urlretrieve(imgurl,figureName)
        #pdf.savefig(figureName)
        print("done.")
        pdf.savefig('denosine0.png')
        x +=1

    pdf.close()
url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+name+"&searcher=drugs&button="
html=(getHtml(url))
print(getImg(html))

