#!/usr/bin/python
# Filename: keyword_only.py
def total(initial=5, *numbers, vegetables):
    count = initial
    print (count)
    for number in numbers:
        count += number
        print(count)
    count += vegetables
    return count
print(total(10, 1, 2, 3, vegetables=50))
#print(total(10, 1, 2, 3))

