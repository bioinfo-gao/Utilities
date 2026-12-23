import re
s=r'abc'
print(re.findall(s, "aaaaaaaaaaaaaaaaaaaaaaaaaaa"))
print(re.findall(s, "aaaabcaaaaaaaaaaaaaaaaaaaaaaa"))
print(re.findall(s, "aaaabcaaaaaaaaaaaaaaaaaaabcaaaa"))

print("---------------")
st='top tip tpp twp tep tfp'
res=r'tip'
print(re.findall(res, st))

res2=r't[io]p'
print(re.findall(res2, st))

res3=r't[^io]p'
print(re.findall(res3, st))

s2="hello world, hello python, hello boy"
res4=r'hello'
res5=r"^hello"
res6=r"boy$"
print(re.findall(res4, s2))
print(re.findall(res5, s2))
print(re.findall(res6, s2))

the_price="hello boy, the price is $78"
res7=r'[$]78'  #方括号中原字符当作普通符合处理 [.*$^]
print(re.findall(res7, the_price))

#print(re.findall(res5, s2))
#print(re.findall(res6, s2))
