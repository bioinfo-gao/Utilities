no_repeated = open('outputSg2_blast_max_num_no_repeat.txt', 'w')
with open('outputSg2_blast_max_num.txt') as f:
    seen = set()
    for line in f:
	items=line.split()
        if items[1] in seen:
            pass
        else:
            seen.add(items[1])
            no_repeated.write(line)
no_repeated.close()
