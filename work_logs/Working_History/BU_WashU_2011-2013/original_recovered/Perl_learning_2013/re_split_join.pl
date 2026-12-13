#!/usr/bin/perl
$string1="Hello there, yabba dabba xyabbadoo";
if ($string1=~/\s(\w+),/){
   print ("the word is $1! \n");
}
$string2="Hello there, yabba dabba xyabbadoo";
my @mylist = split /\s+/,$string2;
print ("My split list results in: @mylist    \n");

 
my $joined_list=join ":", @mylist;
print ("the joined list is   $joined_list ! \n");


