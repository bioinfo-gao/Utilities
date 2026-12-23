#!/usr/bin/perl

my $chr = "chr20";

my $samples = "/REDACTED_PATH/sample_001";

my $individual_line  = $samples; 

my $file_path   = $samples; $file_path   =~ s/[^\/]*$//g;
my $file_name   = $samples; $file_name   =~ s/.*\///g;
my $sample_name  = $file_name 

chdir($file_path);

## Samdump
system("/home/gaoz/bin/sratoolkit.2.3.2-5-centos_linux64/bin/sam-dump -r --aligned-region $chr $individual_line > $sample_name\'_'$chr.sam");
system("/home/gaoz/bin/samtools-0.1.19/samtools view -Sb $sample_name\'_'$chr.sam > $sample_name\'_'$chr.bam");
system("/home/gaoz/bin/samtools-0.1.19/samtools sort $sample_name\'_'$chr.bam $sample_name\'_'$chr.sorted");
system("/home/gaoz/bin/samtools-0.1.19/samtools index $sample_name\'_'$chr.sorted.bam");


