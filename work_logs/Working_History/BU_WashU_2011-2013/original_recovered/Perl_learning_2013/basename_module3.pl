#!/usr/bin/perl

use File::Basename;

$samples = "/mnt/isilon/maris_lab/target_nbl_ngs/CGI_WGS_73_SRA/28994/reads/NBL/TARGET-30-PATFXV/normal_sample/TARGET-30-PATFXV-10A-01D/SRX205058/SRR618223/SRR618223.sra.ncbi_enc";

my $dirname = File::Basename::dirname($samples);
my $dirname1 = File::Basename::dirname $samples;

print ("The dirname  is $dirname");
print ("\n");

print ("The dirname  is $dirname1");
print ("\n");


 
