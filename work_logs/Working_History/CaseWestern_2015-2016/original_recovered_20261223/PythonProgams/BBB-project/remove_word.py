def removeUnrelatedSideEffects(a,b,c,d):
    bad_words = [str(a), str(b),str(c),str(d)]
    with open('E:\Dropbox\MachingLearning-practice\selected-BBB-side-effects.txt') as oldfile, open('E:\Dropbox\MachingLearning-practice\selected-BBB-side-effect1.txt', 'w') as newfile:
        for line in oldfile:
            if not any(bad_word in line for bad_word in bad_words):
                newfile.write(line)

            
#removeUnrelatedSideEffects('Obesity','Weight decreased','Neoplasm','Chronic myeloid leukaemia')
