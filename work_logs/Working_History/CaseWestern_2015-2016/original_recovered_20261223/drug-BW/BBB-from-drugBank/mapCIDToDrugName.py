from pyexcel.ext import plugin
import pyexcel as pe
import pyexcel.ext.xlsx # import it to handle xlsx file
th = pe.get_records(file_name='Remaining_CID.xlsx')
#> for record in records:
#th=Table.Read('Remaining_CID.xlsx',{'colnames':True})
fh=Molfile('Remaining_CID.sdf','w',{'writelist':'E_CID E_DRUGBANK_ID','writeflags':'compute'})
print('Process',th.nrows,' table rows')
th.loop(variable='row',function="""
try:
    eh=Ens('name:'+row[2])
    fh.write(eh)
    eh.delete()
except:
    print('Cannot resolve name',row[2])
""")
