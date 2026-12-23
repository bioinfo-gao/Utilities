#!/usr/bin/python3

# simple fibonacci series
# the sum of two elements defines the next set
class Fibonacci():
    def __init__(self, x, y):
        self.a = x
        self.b = y

    def series(self):
        while(True):
            yield(self.b)
            self.a, self.b = self.b, self.a + self.b

f = Fibonacci(0, 1)
print(f.a)
print(f.b)

for r in f.series():
    if r > 100: break    
    print(r, end=' ')

