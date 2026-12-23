a1=[1,2,3]
a2=[4,5,6]
def mf(x,y):
    return x*y
z1=map(mf,a1,a2)
for xi in z1:
    print (xi)
