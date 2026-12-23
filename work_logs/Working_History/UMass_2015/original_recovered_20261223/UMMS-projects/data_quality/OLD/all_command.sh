
bowtie2 -f --threads 4  --very-sensitive-local -x IntronD -U contigs_for_D.fa | samtools view -bS -q 1 - > contigs_for_D_IntronD.fasta.bt2.bam  2>  contigs_for_D_IntronD.fasta.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 

samtools view contigs_for_D_IntronP.fasta.bt2.bam| wc -l
samtools sort contigs_for_D_IntronD.fasta.bt2.bam contigs_for_D_IntronD_sorted.bt2
samtools index contigs_for_D_IntronD_sorted.bt2.bam contigs_for_D_IntronD_sorted.bt2.bam.bai

