#!/usr/bin/python
# Filename: using_file.py
import time
with open('poem.txt') as f:
    for line in f:
        print(line, end='')
print('(UUUUUUUUUUCleaning Up: Closed the file)')
