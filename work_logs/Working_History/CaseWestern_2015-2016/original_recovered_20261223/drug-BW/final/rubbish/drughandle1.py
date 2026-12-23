import re
import urllib

def getHtml(url):
    page=urllib.urlopen(url)
    html=page.read()
    return html

def main():
    
    sourcefile = open('drugName.txt') # source file 
    data=sourcefile.readlines()
    sourcefile.close()
    outfile=open('drugNameWithFigure.txt','wb') 

    for i in range(len(data)):
        drugName= data[i]
        drugString=b''+str(i+1) + '\t'+ data[i]+'\n'   
        outfile.write(drugString)
        url="http://www.drugbank.ca/unearth/q?utf8=%E2%9C%93&query="+drugName+"&searcher=drugs&button="
        html=(getHtml(url))
    
        reg='href="(http://moldb.wishartlab.com/molecules/.*?\.png)"'
        img_re=re.compile(reg)
        imglist=re.findall(img_re, html)

        x=0	
        buffersize = 50000
        for imgurl in imglist:
            figureName= drugName+'%s.png' % x
            outputFigureName = 'new_' + figureName
            urllib.urlretrieve(imgurl,figureName)
            infile = open(figureName, 'rb')
            outfile = open(outputFigureName,'wb')
            buffer = infile.read(buffersize)
            while len(buffer):
                outfile.write(buffer)
                buffer = infile.read(buffersize)
            print("done.")
            x +=1
	
    outfile.close()
if __name__ == "__main__": main()


