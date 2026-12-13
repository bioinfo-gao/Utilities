#!/usr/bin/perl
use File::Basename
my $name = "/usr/bin/per";
(my $bname = $name) =~s#.*/##;
print $bname,"\n";
my $basename = basename $name;
print $basename,"\n";

