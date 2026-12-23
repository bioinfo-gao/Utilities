import re
import urllib

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def getImg(html):
    reg=r'src="(.*\.jpg)"'
    imgre=re.compile(reg)
    imglist=re.findall(imgre, html)
    #"""    print(imglist)
    print("===============")
    print(imglist[0])
    """print("===============")
    print(imglist[0][0])
    print("===============")
    """
    #   x=0
    #for imgurl in imglist:
    #    print(imgurl)
#        urllib.urlretrieve(imgurl,'%s.jpg' % x)
#        x +=1

html=(getHtml("http://www.cnbeta.com/"))
print(getImg(html))


