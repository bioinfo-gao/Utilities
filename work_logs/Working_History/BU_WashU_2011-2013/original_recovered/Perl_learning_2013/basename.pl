#!/usr/bin/perl

my $samples = "/mnt/isilon/maris_lab/target_nbl_ngs/CGI_WGS_73_SRA/28994/reads/NBL/TARGET-30-PATFXV/normal_sample/TARGET-30-PATFXV-10A-01D/SRX205058/SRR618223/SRR618223.sra.ncbi_enc" ;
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


 
