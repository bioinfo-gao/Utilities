#!/usr/bin/python
# Filename: pickling.py
import pickle
# the name of the file where we will store the object
fh = open("spdict.data", "wb")
# the dictionary to store
SPdict= [("red",1),("green",2),("blue",3),("black",4)]
pickle.dump(SPdict, fh) # dump the object to a file
fh.close()

f = open('spdict.data', 'rb')
storedlist = pickle.load(f) #load the object from the file
print(storedlist)
f.close() 
