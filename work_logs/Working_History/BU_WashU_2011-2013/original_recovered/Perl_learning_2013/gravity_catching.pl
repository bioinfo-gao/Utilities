#! /usr/bin/perl

# note the \n effects
my $now =`date`;
print ("The date function is catched and  stored in \$now and it's $now");

# note the chomp to remove \n
my $now_nonewline =`date`;
chomp $now_nonewline ;
print ("The date function is catched and stored in $now_nonewline, but it has now new line and has to be added manually.\n");

