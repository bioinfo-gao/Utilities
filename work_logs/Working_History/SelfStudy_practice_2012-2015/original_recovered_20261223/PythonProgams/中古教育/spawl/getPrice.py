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
    f1=open('pricelist.txt','a')
    f1.writelines(pricelist)
    f1.close()

html=(getHtml("https://autos.yahoo.com/used-cars/?listingtype=used&make=subaru&model=legacy"))
getPrice(html)
