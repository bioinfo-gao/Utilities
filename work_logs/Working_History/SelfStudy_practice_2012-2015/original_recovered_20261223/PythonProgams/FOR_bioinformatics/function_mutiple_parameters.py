def savelist3(L,fname):
    """ A list (L) is saved to a file (fname) """
    with open(fname,"w") as fh:
        print(*L,sep='\n',file=fh) 
    return None 
