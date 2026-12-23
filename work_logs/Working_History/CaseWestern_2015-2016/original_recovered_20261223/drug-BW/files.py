#!/usr/bin/python3
# Author: Zhen Gao Email: biology.gao@gmail.com

def main():
    buffersize = 50000
    infile = open('olives.jpg', 'rb')
    outfile = open('new.jpg','wb')
    buffer = infile.read(buffersize)
    while len(buffer):
        outfile.write(buffer)
        buffer = infile.read(buffersize)
    print("done.")
if __name__ == "__main__": main()
