import os,os.path,re
import urllib#,urllib2


def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def main():
    Hao_2015_file = open('ALL-data-Singapore-Doniger-zhen-CID-439-to-end.csv') # source file
    lines2 = Hao_2015_file.readlines() 
    rows2 = len(lines2)
    Hao_2015_map_file = open('ALL-data-Singapore-Doniger-zhen-Chemical-features-439-to-end.csv','w')
    output_file=open('html.txt', 'w')

    matched_times = 0
    for j in range(1): #rows2):
        info = lines2[j].strip()
        items  = info.split(',')
        CID=items[1].strip()
        found = False

        url="https://pubchem.ncbi.nlm.nih.gov/compound/"+str(CID)
        html=(getHtml(url))

        #print(html)
        output_file.write(html)




if __name__ == "__main__": main()


