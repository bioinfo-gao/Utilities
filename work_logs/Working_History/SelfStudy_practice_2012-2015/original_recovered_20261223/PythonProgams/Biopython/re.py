import re
mo= re.search("hello","Hello, world hello python")
print(mo.group())
print(mo.span())
mo2= re.search("[Hh]ello","Hello, world hello python")
print(mo2.group())
print(mo2.span())
mo3= re.findall("[Hh]ello","Hello, world hello python")
print(mo3)
mos= re.finditer("[Hh]ello","Hello, world hello python")
for x in mos:
    print(x.group())
    print(x.span())
