#!/usr/bin/ env python


def x(f):
    def _call(*args, **kwargs):
        print ('*'*40)
        try:
            return f(*args, **kwargs) # here () is needed
        except:
            print ('param type erroe')
    return _call   # here () is not needed

@x
def a(m,z):
    print ('this is AAAAAAAAAA')
    for i in m+z:
        print (i)

@x
def b(m):
    print ('this is BBBBBBBBBB')
    for k, v in m.items():
        print ('the key {} has value {}'.format(k,v))


a([1,2,3],[7,8,9])
b({'u':'a','y':1,'z':288}) #1
b(dict(u='a',y=1,z=288))   #2, one of method 1,2 would be ok 
