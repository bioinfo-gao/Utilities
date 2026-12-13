#!/usr/bin/perl
sub max{
    my($current_max)=shift @_;
    foreach(@_){
        if ($_>$current_max){
            $current_max=$_;
        }    
    }
   print ("$current_max"," \n");
   $curren_max;
}

$maximum =&max(2,3,5,8,99,0,8);
