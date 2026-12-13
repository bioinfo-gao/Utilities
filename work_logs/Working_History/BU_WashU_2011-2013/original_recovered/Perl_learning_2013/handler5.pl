#!/usr/bin/perl

open BEDROCK, ">>", "infor.txt";
select BEDROCK;

print "this is a sample of handler\n";
print "change output to a handler instead of STDOUT\n";

select STDOUT;
print "this is a sample of handler\n";
print "change output to a handler instead of STDOUT\n";


