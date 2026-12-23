import re
import urllib

name='estradiol'

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def getImg(html):

    position='<div class="structure">'
    p_re=re.compile(position)

    reg=r'href="(.*\.png)"'
    i_re=re.compile(reg)
         
    pos=p_re.search(html)
    if pos != None:
        start=pos.start()
        imglist=i_re.findall(html, start)
#        img=i_re.search(html, start)
#        print(imglist[0])
#        urllib.urlretrieve(img)#,"name.png")# % name)

        for imgurl in imglist:
            print(imgurl)
#        urllib.urlretrieve(imgurl,'%s.jpg' % x)
#        x +=1

url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+"estradiol"+"&searcher=drugs&button="
html=(getHtml(url))
#print(html)
print(getImg(html))
