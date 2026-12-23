#!/usr/bin/python
# Filename: set.py

set1 = set(['apple', 'mango', 'carrot', 'banana'])
set2 = set1.copy()
#set2 = set2.add("peach")
#set2 =set2.remove("apple")
set3= set1.intersection(set2)
print(set1)
print(set2)
print("tge intersection of the two sets is set3") 
print(set3)
