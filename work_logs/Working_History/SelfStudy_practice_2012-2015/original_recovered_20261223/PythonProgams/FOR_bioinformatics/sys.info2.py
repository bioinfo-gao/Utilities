import sys

try:
    x=open('a_random_file')
except:
    a,b = sys.exc_info()[:2]
    print('Error name %s'%a.__name__)
    print('Error code %s'%b.args[0])
    print('Error message %s'%b.args[1]) 
