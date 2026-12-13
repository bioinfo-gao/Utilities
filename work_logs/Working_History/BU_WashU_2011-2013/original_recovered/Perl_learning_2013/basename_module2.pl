#!/usr/bin/perl

use File::Basename;

$samples = "/mnt/isilon/maris_lab/target_nbl_ngs/CGI_WGS_73_SRA/28994/reads/NBL/TARGET-30-PATFXV/normal_sample/TARGET-30-PATFXV-10A-01D/SRX205058/SRR618223/SRR618223.sra.ncbi_enc";

my $basename = basename($samples);
print ("The basename  is $basename");
print ("\n");



 
