bowtie2 -f --threads 4 --very-sensitive-local -x /home/gao/Dropbox/Dan/analysis-6-01/wt_ref_corrected_by_reads -U Wt_pure_del.fa | samtools view -bS -q 1 - >  Wt_pure_del.bt2.bam  2>  Wt_pure_del.bt2.log 
samtools view  Wt_pure_del.bt2.bam |wc -l
samtools sort  Wt_pure_del.bt2.bam Wt_pure_del_sorted.bt2
samtools index Wt_pure_del_sorted.bt2.bam 
