#!/usr/bin/python
# Filename: total.py
def total(initial=5, *, vegetables):
    count = initial
    count += vegetables
    return count
print(total(10, vegetables=50) )
