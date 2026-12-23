#!/usr/bin/python
import csv
import sys
if len(sys.argv) < 3:
    sys.exit("Usage: csv2tsv.py From_step_4_Training_SideEffects-Rank.csv From_step_4_Training_SideEffects-Rank.tsv")
csv.field_size_limit(sys.maxsize)
csv.writer(open(sys.argv[2], 'w+'), delimiter="\t").writerows(csv.reader(open(sys.argv[1])))
