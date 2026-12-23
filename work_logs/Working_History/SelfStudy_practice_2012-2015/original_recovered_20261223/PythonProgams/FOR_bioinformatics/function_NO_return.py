def savelist2(L,fname):
    """ A list (L) is saved to a file (fname) """
    fh = open(fname,"w")
    for x in L:
        print(x,file=fh)
    fh.close() 
    return None 
