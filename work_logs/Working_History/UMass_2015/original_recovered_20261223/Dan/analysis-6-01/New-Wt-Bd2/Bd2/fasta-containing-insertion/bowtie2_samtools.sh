bowtie2 -f --threads 4 --very-sensitive-local -x /home/gao/Dropbox/Dan/analysis-6-01/wt_ref_corrected_by_reads -U Bd2_pure_insert.fa | samtools view -bS -q 1 - >  Bd2_pure_insert.bt2.bam  2>  Bd2_pure_insert.bt2.log 
samtools view  Bd2_pure_insert.bt2.bam |wc -l
samtools sort  Bd2_pure_insert.bt2.bam Bd2_pure_insert_sorted.bt2
samtools index Bd2_pure_insert_sorted.bt2.bam 
