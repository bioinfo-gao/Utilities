def removeUnrelatedSideEffects(a,b,c,d):
    bad_words = [str(a), str(b),str(c),str(d)]
    with open('/home/gao/Dropbox/MachingLearning-practice/pure_side_effects.txt') as oldfile,\
         open('/home/gao/Dropbox/MachingLearning-practice/pure_side_effect1.txt', 'w') as newfile:
        for line in oldfile:
            if not any(bad_word in line for bad_word in bad_words):
                newfile.write(line)

            
#removeUnrelatedSideEffects('Obesity','Weight decreased','Neoplasm','Chronic myeloid leukaemia')
