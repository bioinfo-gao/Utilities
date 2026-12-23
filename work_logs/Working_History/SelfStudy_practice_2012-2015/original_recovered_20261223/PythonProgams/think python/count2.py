def countdown2(s,n):
    if n<=0:
        print ("finished")
        return ("done")
    print (s)
    countdown2(s,n-1)
