def countdown(n):
    if n<=0:
        print ("finished")
    else:
        print (n, "\n")
        countdown(n-1)
