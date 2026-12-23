#!/usr/bin/python
# Filename: using_file.py
import time
try:
    f = open('poem.txt')
    while True:
        line = f.readline()
        if len(line) == 0:
            break
        print(line, end='')
        time.sleep(2)
except KeyboardInterrupt:
    print("Hey, you canncelled the reading")
finally:
    f.close() # close the file
    print('(Cleaning Up: Closed the file)')
