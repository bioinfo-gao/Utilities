#!/usr/bin/perl

sub list_reversed_list{
    if($_[0]<$_[1]){
        $_[0]..$_[1]
    }else{
        $_[1]..$_[0];
    }
}
@result=&list_reversed_list(15, 10);
print "@result\n";

