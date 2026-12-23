num1=[1,2,3,3,3,4,5,6,1,0,8]
temp=[]
for i in num1:
    if i not in temp:
        temp.append(i)
print (temp)
