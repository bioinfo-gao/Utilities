import re
regex= re.compile("(?:GC){3,}")
seq="ATGATCGTACTGCGCGCTTCATGTGATGCGCGCGCGCAGACTATAAG"
print("before:", seq)
print("Modified:", regex.sub("",seq))
