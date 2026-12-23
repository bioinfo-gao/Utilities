import sys,re

def main():
    fh1 =  open('total-temp.txt', 'r') 
    fh1_list = fh1.read().split("\n")
    fh2 = open('for_selection_effect.txt', 'r') 
    fh2_list = fh2.read().split("\n")

    for i, dom in enumerate(fh2_list):
        for line in fh1_list:
            if re.match(line.strip(), fh2_list[i].strip(), re.I):
            #if fh2_list[i].match(line, re.I):
                del fh2_list[i]

    fh3 = open('remaining_effect.txt', 'w') 
    for line in sorted(fh2_list):
        fh3.write(line+'\n')

if __name__ == "__main__": main()
