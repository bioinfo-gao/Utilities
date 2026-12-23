#coding:utf8
import os
print(os.getcwd())
def dirList(path):
    filelist = os.listdir(path)
    fpath=os.getcwd()
    allfile=[]
    for filename in filelist:
        filepath = os.path.join(fpath, filename)
        if os.path.isdir(filepath):
            dirList(filepath)
        allfile.append(filepath)

    return allfile


#os.listdir(os.getcwd())

allfile = dirList('testdir') #F:\\金山快盘\\ProgramCodes\\PythonProgams\\中古教育\\
print allfile
