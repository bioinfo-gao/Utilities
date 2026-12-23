#!/usr/bin/python3
# Filename: func_key.py
def powersum(power, *num):
    total=0
    for i in num:
        total += pow(i, power)
    return total
print(powersum(3, 7))
print(powersum(2,3,4))
