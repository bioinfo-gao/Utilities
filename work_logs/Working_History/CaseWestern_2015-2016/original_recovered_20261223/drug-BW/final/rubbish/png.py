import matplotlib.backends.backend_pdf
from matplotlib import pyplot as plt

#for i in range(10):
fig0 = plt.figure()
fig1 = plt.figure()
fig2 = plt.figure()
pdf = matplotlib.backends.backend_pdf.PdfPages("output.pdf")
for fig in xrange(1, plt.figure().number): ## will open an empty extra figure :(
    pdf.savefig( fig )
pdf.close()
