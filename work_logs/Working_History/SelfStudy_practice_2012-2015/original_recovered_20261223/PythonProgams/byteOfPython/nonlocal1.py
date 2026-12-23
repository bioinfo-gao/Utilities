#!/usr/bin/python
# Filename: nonlocal.py
x=23
def funO():
    x=2
    print ("x is :", x)
    def funI():
        nonlocal x
        x = 55
        print("the nonlocal x is :", x)
    funI()
    print ("noe the x is :", x)
funO() #print(total(10, 1, 2, 3))

print ("the x out of function is :", x)
