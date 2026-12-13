#!/usr/bin/perl
use 5.010;

running_sum(5,6);
running_sum(1..6);
running_sum(reverse (2..6));

sub running_sum{
    state $sum=0;
    state @numbers;
    
    foreach my $num (@_){
        push @numbers, $num;
        $sum += $num;
    }
    say "The sum of (@numbers) is $sum";
}

