#!/usr/bin/perl

sub list_reversed_list{
    if($fed<$barn){
        $fed..$barn;
    }else{
        $barn..$fed;
    }
}
$fed=7;
$barn=11;
@result=&list_reversed_list;
print "@result\n";

