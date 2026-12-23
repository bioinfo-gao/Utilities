# -f option means use fasta format
bowtie2 --threads 4  --very-sensitive-local -f -x ../Fishing_regin/IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x ../Fishing_regin/IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
