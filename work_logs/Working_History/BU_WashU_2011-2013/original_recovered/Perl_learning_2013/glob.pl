#!/usr/bin/perl

@all_perl_file = glob "*.pl";
$count=0;
foreach $file (@all_perl_file){
    $count++;
    print "the file name is $file, the count is $count\n";
}



