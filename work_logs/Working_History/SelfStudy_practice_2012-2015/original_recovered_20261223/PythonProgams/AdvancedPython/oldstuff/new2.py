#!/usr/bin/python
# -*- coding: utf-8 -*-
abc = '''this is verty giood aobe right'''
print 'hello workd'
print abc
ad = 'thiis verty giood aobe right'
print ad
signal_peptide = 'MASKATLLLAFTLLFATCIA'
c = signal_peptide
print signal_peptide.lower()
d = c.count('A')
print d
per = d / c.__len__()
print per
fg = 'Alex Doe,5555-2333,nobody@example.com'.split(',')
print fg
first_list = [1, 2, 3, 4, 5]
other_list = [1, 'two', 3, 4, 'last']
nested_list = [1, 'two', first_list, 4, 'last']
print nested_list
codons = [None] * 5
print codons
l1 = list(c)
print l1
l2 = ''.join(l1)
print l2
a = [1, 2, 3]
b = a
c = b.pop()
print (c, a, b)
import copy
e = ['a1', 'b2', 'c3']
f = copy.copy(e)
print f.pop()
print e
point = (23, 56, 11)
print point
