samtools view  Bd1-fq.bt2.bam |wc -l
samtools sort  Bd1-fq.bt2.bam Bd1-fq-sorted.bt2
samtools index Bd1-fq-sorted.bt2.bam 

