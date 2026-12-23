#!/usr/bin/python
# Filename: using_name.py
if __name__=='__main__':
    print("this is a stand alone program")
else:
    print("I am used by other module")

def printMax(x,y):
    ''' Print the maximum of two numbers.

     the two values must be integers. '''

    if x>y:
        print (x, 'is maximum')
    else:
        print(y, 'is the maximn')

printMax(2,8)
print(printMax.__doc__)
help(printMax)
