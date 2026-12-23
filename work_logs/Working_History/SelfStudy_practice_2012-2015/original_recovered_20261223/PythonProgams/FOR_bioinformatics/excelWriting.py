import xlwt3 as xlwt
list1 = [1,2,3,4,5]
list2 = [234, 267,287,301,331]
wb=xlwt.Workbook()
ws=wb.add_sheet('First_sheet')
ws.write(0,0,'Column A')
ws.write(0,1,'Column B')
i=1
for x,y in zip(list1, list2):
    ws.write(i,0,x)
    ws.write(i,1,y)
    i+=1
wb.save('myfile1.xls')
