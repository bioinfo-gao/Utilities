import re
import urllib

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
    for imgurl in imglist:
        urllib.urlretrieve(imgurl,name+'%s.png' % x)
        x +=1
url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+name+"&searcher=drugs&button="
html=(getHtml(url))
print(getImg(html))

