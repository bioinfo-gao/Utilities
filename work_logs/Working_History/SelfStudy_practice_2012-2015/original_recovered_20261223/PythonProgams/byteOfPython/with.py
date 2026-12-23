#!/usr/bin/python
# Filename: with.py

with open("poem.txt") as f:
    for line in f:
        print(line, end= '')
