#!/usr/bin/perl

if (! open PASSWD, "/etc/passwd"){
   die "How did you get logged in ($!)";
}
while(<PASSWD>){
   chomp;
   print "I sam $_ \n";
}
