import re 
seq = "ATATAAGATGCGCGCGCTTATGCGCGCA" 
rgx = re.compile("TAT") 
i = 1 
for mo in rgx.finditer(seq):
    print('Ocurrence %s: %s' %(i, mo.group()))
    print('Position: From %s to %s' %(mo.start(),mo.end()))
    print('Position: From %s to %s' %(mo.span()))
    print('Position: From %s to %s' %(mo.span()[0],mo.span()[1]))
    i += 1 
