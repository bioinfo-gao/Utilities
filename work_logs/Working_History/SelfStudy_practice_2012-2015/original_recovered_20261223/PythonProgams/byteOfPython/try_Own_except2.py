#!/usr/bin/python
# Filename: except.py

class ShortInputException(Exception):
    '''A user defined exception class'''
    def __init__(self, length,atleast):
        Exception.__init__(self)
        self.length=length
        self.atleast=atleast

try:
    text=input("enter some sting")
    if len(text) <3:
        raise ShortInputException(len(text),3)
except EOFError:
    print("Why you do an EOF")
except ShortInputException as ss:
    print("ShortInputException: the input was {0}, ecpected is at least{1}"\
          .format(ss.length, ss.atleast))
else:
    print('no exception raised')
