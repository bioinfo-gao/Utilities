import re
import urllib

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def getPrice(html):
    reg=r"(\$.+)"
    pricere=re.compile(reg)
    pricelist=re.findall(pricere, html)
    return pricelist
#   x=0
#    for imgurl in pricelistlist:
#        urllib.urlretrieve(imgurl,'%s.jpg' % x)
#        x +=1

html=(getHtml("https://autos.yahoo.com/used-cars/?listingtype=used&make=subaru&model=legacy"))
print(getPrice(html))
