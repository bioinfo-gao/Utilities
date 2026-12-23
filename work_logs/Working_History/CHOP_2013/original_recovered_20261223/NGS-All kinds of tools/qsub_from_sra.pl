#$ -S /usr/bin/perl
#$ -j y
#$ -t 1-9
#$ -V
#$ -l mem_free=3G,h_vmem=3G
#$ -pe smp 10

#use File::chdir;
# When a single command in the array job is sent to a compute node,
# its task number is stored in the variable SGE_TASK_ID,
# so we can use the value of that variable to get the results we want:

my $chr = "chr20";

my @samples = qw(
/REDACTED_PATH/sample_001
/REDACTED_PATH/sample_002
/REDACTED_PATH/sample_003
/REDACTED_PATH/sample_004
/REDACTED_PATH/sample_005
/REDACTED_PATH/sample_006
/REDACTED_PATH/sample_007
/REDACTED_PATH/sample_008
/REDACTED_PATH/sample_009
);

my $id = $ENV{SGE_TASK_ID}-1;
my $individual_line  = $samples[$id]; 

my $file_path   = $samples[$id]; $file_path   =~ s/[^\/]*$//g;
my $file_name   = $samples[$id]; $file_name   =~ s/.*\///g;
my $sample_name  = $file_name 

chdir($file_path);

## Samdump
system("/home/gaoz/bin/sratoolkit.2.3.2-5-centos_linux64/bin/sam-dump -r --aligned-region $individual_line > $sample_name\'_'$chr.sam");
system("/home/gaoz/bin/samtools-0.1.19/samtools view -Sb $sample_name\'_'$chr.sam > $sample_name\'_'$chr.bam");
system("/home/gaoz/bin/samtools-0.1.19/samtools sort $sample_name\'_'$chr.bam $sample_name\'_'$chr.sorted");
system("/home/gaoz/bin/samtools-0.1.19/samtools index $sample_name\'_'$chr.sorted.bam");


