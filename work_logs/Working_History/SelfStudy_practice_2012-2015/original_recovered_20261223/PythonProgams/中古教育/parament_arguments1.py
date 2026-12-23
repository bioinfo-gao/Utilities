t1=(1,2)
def fun1(x):
	print (x)
fun(t1) # may input an argument of a tuple, result is (1, 2)
def fun2(x,y):
	print (x+y)
fun2(*t1) #The contention of a tuple as arguments, result is3

d={"age":30, "name":"zhen"}
def fun3(name, age):
	print (name)
	print (age)

fun3("pig", 88) 
fun3(**d) # the d used as a dictionary

 