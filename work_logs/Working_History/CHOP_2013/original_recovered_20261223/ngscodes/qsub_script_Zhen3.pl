#$ -S /usr/bin/perl # what shell to use, tcsh or sh or whatever you prefer
#$ -j y  #(-join yes): "joins" the error-output with the standard output
#$ -t 1-73 #(-t start-stop, submit an "array" job, that run the job multiple times, but set SGE_TASK_ID to the value start, then start+step, etc., up through stop)
#$ -V  # -V  Specifies that all environment variables active within the qsub utility be exported to the context of the job.
#$ -l mem_free=32G,h_vmem=32G  #(request a node with free memory of at least 32G, and stops if it takes more than 32G)
#$ -pe smp 10 # -pe: parallel_environment, means you need 10 CPUs

# use File::chdir;
# When a single command in the array job is sent to a compute node,
# its task number is stored in the variable SGE_TASK_ID,
# so we can use the value of that variable to get the results we want:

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
/REDACTED_PATH/sample_010
/REDACTED_PATH/sample_011
/REDACTED_PATH/sample_012
/REDACTED_PATH/sample_013
/REDACTED_PATH/sample_014
/REDACTED_PATH/sample_015
/REDACTED_PATH/sample_016
/REDACTED_PATH/sample_017
/REDACTED_PATH/sample_018
/REDACTED_PATH/sample_019
/REDACTED_PATH/sample_020
/REDACTED_PATH/sample_021
/REDACTED_PATH/sample_022
/REDACTED_PATH/sample_023
/REDACTED_PATH/sample_024
/REDACTED_PATH/sample_025
/REDACTED_PATH/sample_026
/REDACTED_PATH/sample_027
/REDACTED_PATH/sample_028
/REDACTED_PATH/sample_029
/REDACTED_PATH/sample_030
/REDACTED_PATH/sample_031
/REDACTED_PATH/sample_032
/REDACTED_PATH/sample_033
/REDACTED_PATH/sample_034
/REDACTED_PATH/sample_035
/REDACTED_PATH/sample_036
/REDACTED_PATH/sample_037
/REDACTED_PATH/sample_038
/REDACTED_PATH/sample_039
/REDACTED_PATH/sample_040
/REDACTED_PATH/sample_041
/REDACTED_PATH/sample_042
/REDACTED_PATH/sample_043
/REDACTED_PATH/sample_044
/REDACTED_PATH/sample_045
/REDACTED_PATH/sample_046
/REDACTED_PATH/sample_047
/REDACTED_PATH/sample_048
/REDACTED_PATH/sample_049
/REDACTED_PATH/sample_050
/REDACTED_PATH/sample_051
/REDACTED_PATH/sample_052
/REDACTED_PATH/sample_053
/REDACTED_PATH/sample_054
/REDACTED_PATH/sample_055
/REDACTED_PATH/sample_056
/REDACTED_PATH/sample_057
/REDACTED_PATH/sample_058
/REDACTED_PATH/sample_059
/REDACTED_PATH/sample_060
/REDACTED_PATH/sample_061
/REDACTED_PATH/sample_062
/REDACTED_PATH/sample_063
/REDACTED_PATH/sample_064
/REDACTED_PATH/sample_065
/REDACTED_PATH/sample_066
/REDACTED_PATH/sample_067
/REDACTED_PATH/sample_068
/REDACTED_PATH/sample_069
/REDACTED_PATH/sample_070
/REDACTED_PATH/sample_071
/REDACTED_PATH/sample_072
/REDACTED_PATH/sample_073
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
my $chr = "chr20";
system("/home/gaoz/bin/sratoolkit.2.3.2-5-centos_linux64/bin/sam-dump -r --aligned-region $chr $file_path$file_name > $sample_name\'_'$chr.sam");
system("/home/gaoz/bin/samtools-0.1.19/samtools view -Sb $sample_name\'_'$chr.sam > $sample_name\'_'$chr.bam");
system("/home/gaoz/bin/samtools-0.1.19/samtools sort $sample_name\'_'$chr.bam $sample_name\'_'$chr.sorted");
system("/home/gaoz/bin/samtools-0.1.19/samtools index $sample_name\'_'$chr.sorted.bam");

