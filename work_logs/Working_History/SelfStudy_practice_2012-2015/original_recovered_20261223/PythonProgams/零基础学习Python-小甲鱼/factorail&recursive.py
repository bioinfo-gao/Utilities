#!/usr/bin/ env python

def factorial(n):
    result=n #because the range function in up to n-1, so n is the last number(n)
    for i in range(1,n):
        result *=i
    return result 

number=int(input('please enter an interger '))

result= factorial(number)

print('%d factorial  is %d' %(number, result))
