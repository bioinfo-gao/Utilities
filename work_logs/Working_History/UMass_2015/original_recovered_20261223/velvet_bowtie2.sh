bowtie2 --threads 4  --very-sensitive-local -x ../Fishing_regin/IntronP -U contigs-newName.fastq | samtools view -bS -q 1 - > contigs-newName.fastq.bt2.bam

#java -jar convertFastaAndQualToFastq.jar contigs.fa > contigs.fastq
