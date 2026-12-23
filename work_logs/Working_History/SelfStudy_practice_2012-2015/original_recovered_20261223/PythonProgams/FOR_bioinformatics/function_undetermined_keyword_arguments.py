def commandline(name, **parameters):
    line = ""
    for parname,parvalue in parameters.iteritems():
        line = line + " -" + parname + " " + parvalue 
    return name+line 

