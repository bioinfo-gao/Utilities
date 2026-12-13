#!/usr/bin/perl

@lines = `perldoc -u -f atan2`;
#@lines2=@lines
foreach (@lines){
    s/\w<([^>]+)>/\U$1/g;
    print ;
}
