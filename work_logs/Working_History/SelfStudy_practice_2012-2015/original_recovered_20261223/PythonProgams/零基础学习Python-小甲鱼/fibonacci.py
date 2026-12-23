#!/usr/bin/ env python

def fab(n):
    if n<1:
        print('mistakes in input')
    if n==1 or n==2:
        return 1
    else:
        return fab(n-1) + fab(n-2) 

number= int(input('please enter a number '))
result= fab(number)
print('%d fabnacci is %d' %(number, result))
