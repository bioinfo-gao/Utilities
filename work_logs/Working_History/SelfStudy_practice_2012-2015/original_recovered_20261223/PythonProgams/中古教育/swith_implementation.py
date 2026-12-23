def add(x,y):
    return x+y
def substract(x,y):
    return x-y
def mulitple(x,y):
    return x*y
def division(x,y):
    return x/y

operator={"+":add, "-":substract,"*":mulitple,"/":division}

def f(x,o,y):
    print ("The results is ", operator.get(o)(x,y))
	
f(3,"+",2)
f(3,"-",2)
f(3,"*",2)
f(3,"/",2)
f(3,"#",2)

	
