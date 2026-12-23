#!/usr/bin/ env python

i=0 # for counting

def hanoi(n,x,y,z):
    global i 
    if n==1:
        print(x, '-->', z)
        i =i+1
    else:
        hanoi(n-1, x,z,y) # move n-1 plates form z to y
        print(x, '-->', z) #move the n plate from z to z
        i = i+1
        hanoi(n-1, y,x,z) # move n-1 plates form y to z

number= int(input('please enter a number of plates '))
hanoi(number, 'x','y','z')
print (i)
