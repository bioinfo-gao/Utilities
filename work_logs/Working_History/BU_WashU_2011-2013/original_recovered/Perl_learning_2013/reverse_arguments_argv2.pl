#!/usr/bin/perl

@ARGV=(5,16);
sub list_reversed_list{
    if($ARGV[0]<$ARGV[1]){
        $ARGV[0]..$ARGV[1]
    }else{
        $ARGV[1]..$ARGV[0];
    }
}
@result=&list_reversed_list;
print "@result\n";

