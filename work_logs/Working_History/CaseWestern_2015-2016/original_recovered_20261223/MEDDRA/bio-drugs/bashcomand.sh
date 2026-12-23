 grep 'Drug and chemical abuse' mdhier.asc > Drug_Chemical_abuse
 grep 'Nervous system disorders' mdhier.asc > Nervous.txt
 
 cut -d '$' -f 5,7 Pyschiatic.txt > Pyschiatic_2_columes.txt
 cut -d '$' -f 5,7 Nervous.txt > Nervous_2_columes.txt
