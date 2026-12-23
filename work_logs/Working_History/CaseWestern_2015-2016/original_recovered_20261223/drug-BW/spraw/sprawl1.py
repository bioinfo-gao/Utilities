import re
import urllib

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def getImg(html):
    reg=r'src="(.*\.jpg)"'
    imgre=re.compile(reg)
    imglist=imgre.findall(html)
    print(imglist)

    x=0
    for imgurl in imglist:
        urllib.urlretrieve(imgurl,'%s.jpg' % x)
        x +=1

html=(getHtml("http://www.cnbeta.com/"))
print(getImg(html))


