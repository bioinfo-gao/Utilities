# -f option means use fasta format
#bowtie2 --threads 4  --very-sensitive-local -x /home/gao/Dropbox/UMMS/DanW/ref_genome/wt_ref_corrected_by_reads -U Bd1.fq | samtools view -bS -q 1 - > Bd1-fq.bt2.bam 2> Bd1-fq.bt2.log 
bowtie2 --threads 4  --very-sensitive-local -x /home/gao/Dropbox/UMMS/DanW/ref_genome/wt_ref_corrected_by_reads -U Bd2.fq | samtools view -bS -q 1 - > Bd2-fq.bt2.bam 2> Bd2-fq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
#bowtie2 --threads 4  --very-sensitive-local -x IntronP -U 1227.fastq | samtools view -bS -q 1 - > 1227_IntronP.fastq.bt2.bam 2>  1227_IntronP.fastq.bt2.log 
