import os
import urllib2
from reportlab.lib.pagesizes import letter
from reportlab.platypus import SimpleDocTemplate, Image

filename0 = 'test.png'
filename1 = 'at.png'
filename2 = 'es.png'
'''
def get_python_image():
        f = open(filename, 'w')
        f.write(response.read())
        f.close()

get_python_image()
'''
doc = SimpleDocTemplate("image.pdf", pagesize=letter)
parts = []
#image = Image(absolute_path,width=2*inch,height=1*inch,kind='proportional')
parts.append(Image(filename0,width=100,height=100))
parts.append(Image(filename1,width=100,height=100))
parts.append(Image(filename2,width=100,height=100))
doc.build(parts) 
