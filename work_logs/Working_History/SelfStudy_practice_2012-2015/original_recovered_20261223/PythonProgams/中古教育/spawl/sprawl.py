import re
import urllib

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html


print(getHtml("https://autos.yahoo.com/used-cars/?listingtype=used&make=subaru&model=legacy"))


