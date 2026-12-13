#!/usr/bin/perl

%hash1=("Zhen"=>36,"Ting"=>31,"Lena"=>3,"Laolao"=>60,"LaoYe"=>58);
foreach $key  (sort keys %hash1){
    $value =$hash1{$key};
    print "$key => $value\n";
}

while (($k, $v)= each  %hash1){
    print "$k => $v\n";
}

