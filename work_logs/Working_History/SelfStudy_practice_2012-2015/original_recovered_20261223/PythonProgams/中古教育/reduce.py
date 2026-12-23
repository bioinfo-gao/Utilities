from functools import reduce # reduce is not gobal in python3 anymore
l=range(1,6)
def f(x,y):
    return x*y
	
print(reduce(f,l)) # reduce is interesting
