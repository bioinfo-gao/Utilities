import matplotlib.backends.backend_pdf
pdf = matplotlib.backends.backend_pdf.PdfPages("output.pdf")
for fig in range(3): ## will open an empty extra figure :(
    name = str(fig)+'.png'
    pdf.savefig( name )
pdf.close()
