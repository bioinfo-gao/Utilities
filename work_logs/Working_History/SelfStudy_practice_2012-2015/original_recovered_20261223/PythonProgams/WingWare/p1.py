#!/usr/env python3

class Bird():
    def __init__(self,kind,call):
        self.call=call
        self.kind=kind
        
    def do_call(self):
        print ("a {} goes {}".format(self.kind, self.call))
    
class Parrot(Bird):
    def __init__(self):
        Bird.__init__(self,"Parrot","Kah!")
        
class Cuckoo(Bird):
    def __init__(self):
        Bird.__init__(self,"Cuckoo","Cuckoo!")  

if __name__ == "__main__":
    parrot = Parrot()
    cuckoo = Cuckoo()
    
    parrot.do_call()
    cuckoo.do_call()
    

        
        
        
        