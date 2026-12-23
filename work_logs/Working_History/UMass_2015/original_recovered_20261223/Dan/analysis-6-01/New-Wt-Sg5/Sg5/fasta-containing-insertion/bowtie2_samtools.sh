bowtie2 -f --threads 4 --very-sensitive-local -x /home/gao/Dropbox/Dan/analysis-6-01/wt_ref_corrected_by_reads -U Sg5_pure_insert.fa | samtools view -bS -q 1 - >  Sg5_pure_insert.bt2.bam  2>  Sg5_pure_insert.bt2.log 
samtools view  Sg5_pure_insert.bt2.bam |wc -l
samtools sort  Sg5_pure_insert.bt2.bam Sg5_pure_insert_sorted.bt2
samtools index Sg5_pure_insert_sorted.bt2.bam 
