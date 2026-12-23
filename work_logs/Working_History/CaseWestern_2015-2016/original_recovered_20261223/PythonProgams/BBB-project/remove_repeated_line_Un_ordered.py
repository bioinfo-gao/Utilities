lines = open('/home/gao/Dropbox/MachingLearning-practice/pure_side_effects_rubbish_removed.txt','r', encoding='utf-8', errors='ignore').readlines()
lines_set = set(lines)
out  = open('/home/gao/Dropbox/MachingLearning-practice/CNS_related_side_effects.txt', 'w',encoding='utf-8', errors='ignore')
for line in lines_set:
    out.write(line)
