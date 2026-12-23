#!/usr/bin/python3

a, b = 5, 1
if a < b:
     print('a ({}) is less than b ({})'.format(a, b))
     print(a , b)
else:
     print('a ({}) is not less than b ({})'.format(a, b))

print  ( a if a<b else b)