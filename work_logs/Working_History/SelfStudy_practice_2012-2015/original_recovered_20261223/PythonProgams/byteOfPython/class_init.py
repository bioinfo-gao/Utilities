#!/usr/bin/python
# Filename: classMethod.py

class person:
    def __init__(self,name):
        self.name=name
    def sayHi(self):
        print("Hellom how are you", self.name)
p=person("Zhen Gao")
print(p)
p.sayHi()

