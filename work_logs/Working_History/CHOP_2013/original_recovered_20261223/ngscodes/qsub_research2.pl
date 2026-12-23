#$ -S /usr/bin/perl
#$ -j y
#$ -t 1-73
#$ -V
#$ -l mem_free=32G,h_vmem=32G
#$ -pe smp 10

#use File::chdir;
# When a single command in the array job is sent to a compute node,
# its task number is stored in the variable SGE_TASK_ID,
# so we can use the value of that variable to get the results we want:

my @samples = qw(
/REDACTED_PATH/sample_001
/REDACTED_PATH/sample_002
/REDACTED_PATH/sample_003
/REDACTED_PATH/sample_004
/REDACTED_PATH/sample_005
);

my $id = $ENV{SGE_TASK_ID}-1;

my $file_path   = $samples[$id]; $file_path   =~ s/[^\/]*$//g;
my $file_name   = $samples[$id]; $file_name   =~ s/.*\///g;
my $file_root   = $file_name;    $file_root   =~ s/.sra.ncbi_enc$//g;
my $sample_name = $file_root;    ##$sample_name =~ s/_R1$//g;

## Set working directory
system("source .bashrc");
chdir($file_path);

## Samdump
my $chr = "chr22";
system("/home/REDACTED/install/sratoolkit.2.2.2b-centos_linux64/bin/sam-dump -r --aligned-region $chr $file_path$file_name > $sample_name\'_'$chr.sam");
system("samtools view -Sb $sample_name\'_'$chr.sam > $sample_name\'_'$chr.bam");
system("samtools sort $sample_name\'_'$chr.bam $sample_name\'_'$chr.sorted");
system("samtools index $sample_name\'_'$chr.sorted.bam");

