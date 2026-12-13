#!/usr/bin/perl

@list1=("line1\n", "line2\n", "lin3\n");
print "@list1";
print @list1;
foreach $i (@list1){
    chomp;
    print $i;
} 
