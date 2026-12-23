#!/usr/bin/python
# Filename: using_list.py
# This is my shopping list
shoplist = ['apple', 'mango', 'carrot', 'banana']
shoplist2 = [3*i for i in shoplist]
print(shoplist2)
shoplist3 = [3*i for i in shoplist if len(i)>=6]
print(shoplist3)
