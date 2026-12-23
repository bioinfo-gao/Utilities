import sys
venue = sys.argv[1]
from reportlab.lib.styles import getSampleStyleSheet 
from reportlab.lib.pagesizes import A4 
from reportlab.lib.units import inch 
from reportlab.platypus import SimpleDocTemplate, Paragraph, Image, Spacer, PageBreak, Table, TableStyle

story = []
story.append(Paragraph('AGtivity Report'))
story.append(Paragraph('This report describes the usage of the AG venue '+venue)

#story.append(Image('test.png'))
#story.append(Spacer(inch, .25*inch))
#story.append(PageBreak())
#doc = SimpleDocTemplate('report.pdf', pagesize = A4, title = "Access Grid Venue Usage Report ", author = "AGSC") 
doc = SimpleDocTemplate('report.pdf') 
doc.build(story)
