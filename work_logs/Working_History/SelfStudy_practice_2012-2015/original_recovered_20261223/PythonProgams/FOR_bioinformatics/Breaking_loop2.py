cc=[('red',1),('green',2),('blue',3),('black',4)]
 
name = 'blue'

for colorp in cc:
    if name==colorp[0]:
        code = colorp[1]
        break
print("the color code is {0}".format(code)) 
