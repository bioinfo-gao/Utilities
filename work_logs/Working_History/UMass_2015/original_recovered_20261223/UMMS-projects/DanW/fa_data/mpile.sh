samtools mpileup -uf ../ref_genome/wt_ref_corrected_by_reads.fa Sg5_sorted.bt2.bam  | bcftools view -bvcg - > var5.raw.bcf  
bcftools view var5.raw.bcf | /usr/share/samtools/vcfutils.pl varFilter -D100 > var5.flt.vcf

#samtools mpileup -DSugf ../ref_genome/wt_ref_corrected_by_reads.fa Sg5_sorted.bt2.bam | bcftools view -Ncvg – > var5.samtools.vcf
#samtools mpileup -DSugf ref.fasta sample.bam | bcftools view -Ncvg – > sample.samtools.vcf


#samtools mpileup -uf ref.fa aln1.bam aln2.bam | bcftools view -bvcg - > var.raw.bcf  
#bcftools view var.raw.bcf | vcfutils.pl varFilter -D100 > var.flt.vcf
