#!/usr/bin/python
# Filename: func_lambda.py
def repeat(b):
    return lambda s: s*b
twice = repeat(5)
print(twice(4)) 
print(twice("weodl  ")) 
