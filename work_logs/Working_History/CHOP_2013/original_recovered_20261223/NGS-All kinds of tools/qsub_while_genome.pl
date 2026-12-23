#$ -S /usr/bin/perl
#$ -j y
#$ -t 1-2
#$ -V
#$ -l mem_free=32G,h_vmem=32G
#$ -pe smp 10

# When a single command in the array job is sent to a compute node,
# its task number is stored in the variable SGE_TASK_ID,
# for the line 2 and 3 only in the available sra file this time. 

my @samples = qw(
/REDACTED_PATH/sample_001
/REDACTED_PATH/sample_002
);

my $id = $ENV{SGE_TASK_ID}-1;

my $individual_line  = $samples[$id]; 

my $file_path   = $individual_line; $file_path   =~ s/[^\/]*$//g;
my $file_name   = $individual_line; $file_name   =~ s/.*\///g;
my $sample_name  = $file_name ;

chdir($file_path);

## Samdump
system("/home/gaoz/bin/sratoolkit.2.3.2-5-centos_linux64/bin/sam-dump -r $individual_line > $sample_name.sam");
system("/home/gaoz/bin/samtools-0.1.19/samtools view -Sb $sample_name.sam > $sample_name.bam");
system("/home/gaoz/bin/samtools-0.1.19/samtools sort $sample_name.bam $sample_name.sorted");
system("/home/gaoz/bin/samtools-0.1.19/samtools index $sample_name.sorted.bam");

