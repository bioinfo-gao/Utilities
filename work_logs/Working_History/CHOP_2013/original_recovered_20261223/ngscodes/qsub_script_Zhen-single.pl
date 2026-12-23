#$ -S /usr/bin/perl
#$ -j y
#$ -V
#$ -l mem_free=32G,h_vmem=32G
#$ -pe smp 10

my $samples = "/REDACTED_PATH/sample_001" ;
$chr = "chr20";

my $file_path=$samples;
print ("the orignial file_path is: $file_path");
print ("\n");
$file_path =~ s/[^\/]*$//g;
print ("The new file_path is $file_path");
print ("\n");

my $file_name=$samples;
print ("the orignial file_anme is:  $file_name");
print ("\n");
$file_name =~ s/.*\///g;
print ("The new file_name is $file_name");
print ("\n");

my $file_root= $file_name;
print  ( "the orignial file_root is:  $file_root");
print ("\n");
$file_root =~ s/.sra.ncbi_enc$//g;
print ("the new file_root is:  $file_root");
print ("\n");
my $sample_name = $file_root;

## Set working directory
system("source .bashrc");
chdir($file_path);

## Samdump
system("/home/gaoz/bin/sratoolkit.2.3.2-5-centos_linux64/bin/sam-dump -r --aligned-region $chr $file_path$file_name > $sample_name\'_'$chr.sam");
system("/home/gaoz/bin/samtools-0.1.19/samtools view -Sb $sample_name\'_'$chr.sam > $sample_name\'_'$chr.bam");
system("/home/gaoz/bin/samtools-0.1.19/samtools sort $sample_name\'_'$chr.bam $sample_name\'_'$chr.sorted");
system("/home/gaoz/bin/samtools-0.1.19/samtools index $sample_name\'_'$chr.sorted.bam");
 