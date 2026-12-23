#!/usr/bin/python
# Filename: continue.py
while True:
    s = input('Enter something, \"quit\" for quit the program : ')
    if s == 'quit':
        break
    if len(s)<3:
        print("too short")
        continue
    print('Length of the string is sufficient, it is', len(s))
print('Done')
