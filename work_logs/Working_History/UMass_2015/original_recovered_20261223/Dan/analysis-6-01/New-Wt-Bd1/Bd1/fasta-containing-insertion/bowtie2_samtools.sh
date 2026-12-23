bowtie2 -f --threads 4 --very-sensitive-local -x /home/gao/Dropbox/Dan/analysis-6-01/wt_ref_corrected_by_reads -U Bd1_pure_insert.fa | samtools view -bS -q 1 - >  Bd1_pure_insert.bt2.bam  2>  Bd1_pure_insert.bt2.log 
samtools view  Bd1_pure_insert.bt2.bam |wc -l
samtools sort  Bd1_pure_insert.bt2.bam Bd1_pure_insert_sorted.bt2
samtools index Bd1_pure_insert_sorted.bt2.bam 
