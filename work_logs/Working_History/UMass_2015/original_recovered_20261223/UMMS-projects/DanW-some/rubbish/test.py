import re


m = re.search("pog", "some text")
if m is None:
    print "Returned None"
else:
    print "Return a match"
