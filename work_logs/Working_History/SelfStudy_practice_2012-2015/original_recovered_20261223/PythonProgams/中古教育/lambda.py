from functools import reduce # reduce is not gobal in python3 anymore
l=range(1,6)
f=lambda x,y:x*y
print(reduce(f,l)) # reduce is interesting
print("---------------")
""" or method2, no name lambda"""

x=reduce(lambda x,y:x*y, l)# lambda 匿名函数
print(x)
