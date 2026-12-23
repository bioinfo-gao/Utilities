def removeUnrelatedSideEffects(a,b,c,d):
    bad_words = [str(a), str(b),str(c),str(d)]
    with open('C:\Users\User\Dropbox\MachingLearning-practice\selected-BBB-side.txt') as oldfile, open('C:\Users\User\Dropbox\MachingLearning-practice\selected-BBB-side1.txt', 'w') as newfile:
        for line in oldfile:
            if not any(bad_word in line for bad_word in bad_words):
                newfile.write(line)

            
#removeUnrelatedSideEffects('Obesity','Weight decreased','Neoplasm','Chronic myeloid leukaemia')
