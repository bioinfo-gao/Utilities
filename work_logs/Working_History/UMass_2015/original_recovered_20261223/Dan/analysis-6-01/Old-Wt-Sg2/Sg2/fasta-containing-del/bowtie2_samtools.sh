bowtie2 -f --threads 4 --very-sensitive-local -x /home/gao/Dropbox/Dan/analysis-6-01/wt_ref_corrected_by_reads -U Sg2_pure_del.fa | samtools view -bS -q 1 - >  Sg2_pure_del.bt2.bam  2>  Sg2_pure_del.bt2.log 
samtools view  Sg2_pure_del.bt2.bam |wc -l
samtools sort  Sg2_pure_del.bt2.bam Sg2_pure_del_sorted.bt2
samtools index Sg2_pure_del_sorted.bt2.bam 
