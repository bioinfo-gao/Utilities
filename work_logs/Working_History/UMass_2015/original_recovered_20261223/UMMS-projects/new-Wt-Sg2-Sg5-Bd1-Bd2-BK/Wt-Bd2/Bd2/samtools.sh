samtools view  Bd2-fq.bt2.bam |wc -l
samtools sort  Bd2-fq.bt2.bam Bd2-fq-sorted.bt2
samtools index Bd2-fq-sorted.bt2.bam 

