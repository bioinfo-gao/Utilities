#!/usr/bin/ env python

def x(f):
    def _call():
        print ('*'*40)
        return f() # here () is needed
    return _call   # here () is not needed

@x
def a():
    print ('this is AAAAAAAAAA')

@x
def b():
    print ('this is BBBBBBBBBB')


a()
b()

p=x(a)
p()
