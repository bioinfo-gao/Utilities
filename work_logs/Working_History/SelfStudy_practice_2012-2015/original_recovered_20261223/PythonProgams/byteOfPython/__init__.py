#!/usr/bin/python
# Filename: simplestclass.py
class Person:
    def __init__(self, name):
        self.name=name
    def sayhi(self):
        print ("HELLO,MY NAME is", self.name)
p = Person("zhen gao")
p.sayhi()
