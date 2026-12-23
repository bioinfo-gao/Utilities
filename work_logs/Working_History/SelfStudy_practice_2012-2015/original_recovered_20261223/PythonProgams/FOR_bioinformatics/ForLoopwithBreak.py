cc= [("red",1),("green",2),("blue",3),("black",4)]
name = "green"
for color in cc:
    if name==color[0]:
        code=color[1]
        break
    
print(code)
