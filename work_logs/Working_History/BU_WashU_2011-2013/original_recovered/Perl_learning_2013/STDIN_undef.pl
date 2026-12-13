#!/usr/bin/perl

$mandonan=<STDIN>;
if (defined($mandonan)){
    print ("The input is $mandonan" );
}else{
    print ("No input finded");
}


$mandonan=undef;
if (defined($mandonan)){
    print ("It's  defined, which is $mandonan" );
}else{
    print ("undefined !!");
}

