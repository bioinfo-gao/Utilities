#coding:utf8
import os
print(os.getcwd())
for path, d, filelist in os.walk('testdir'):
        for filename in filelist:
            print os.path.join(path,filename)



            
