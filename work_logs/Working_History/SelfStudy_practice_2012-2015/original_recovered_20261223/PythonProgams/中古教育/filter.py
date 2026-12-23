def f(x):
    if x>5:
        return True

def fun1(x):
    if x%2==0:
        return True
    

l=range(10)

f1=filter(f,l)
for x in f1:
    print (x)

f2=filter(fun1,l)
for x in f2:
    print (x)
