#!/usr/bin/python
# Filename: except.py
try:
    text=input("enter some sting")
except EOFError:
    print("Why you do an EOF")
except KeyboardInterrupt:
    print("You canceled the operation")
else:
    print('you enterd {0}'.format(text))
