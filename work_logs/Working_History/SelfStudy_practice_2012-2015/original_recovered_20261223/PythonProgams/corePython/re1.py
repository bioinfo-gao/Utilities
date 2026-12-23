import re
bt = 'bat|bet|bit'             # regex pattern: bat, bet, bit 
m = re.match(bt, 'bat')        # 'bat' is a match 
if m is not None:
    print(m.group()) 
m = re.match(bt, 'blt')        # no match for 'blt' 
if m is not None:
    print(m.group()) 
m = re.match(bt, 'He bit me!') # does not match string,match需要完全一致
if m is not None:
    print(m.group()) 
m = re.search(bt, 'He bit me!') # "search", found 'bit' via search 
if m is not None:
    print(m.group()) 
     
