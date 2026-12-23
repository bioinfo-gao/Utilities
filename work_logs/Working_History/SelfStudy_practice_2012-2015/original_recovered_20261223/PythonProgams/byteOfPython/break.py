#!/usr/bin/python
# Filename: break.py
while True:
    s = (input('Enter something, \"quit\" for quit the program : '))
    if s == 'quit':
        break
    print('Length of the string is', len(s))
print('Done')
