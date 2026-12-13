#!/usr/bin/perl

%hash1=("Zhen",36,"Ting",31,"Lena",3,"Laolao",60,"LaoYe",58);
print $hash1{"Zhen"};
print "\n";
print %hash1;
print "\n";
@hash_list=%hash1;
print "@hash_list\n";
print @hash_list;
print "\n";
%reversed_hash=reverse %hash1;
print %reversed_hash;
print "\n";

