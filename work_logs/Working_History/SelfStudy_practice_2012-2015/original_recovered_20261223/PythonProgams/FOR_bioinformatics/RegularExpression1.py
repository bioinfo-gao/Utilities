import re
mo=re.search("hello", "Hello world, hello xiaobao")
print(mo.group())
print(mo.span())
mo2=re.findall("[Hh]ello", "Hello world, hello xiaobao")
print(mo2)
mo3=re.finditer("[hH]ello", "Hello world, hello xiaobao")
for x in mo3:
    print(x.group())
    print(x.span())
