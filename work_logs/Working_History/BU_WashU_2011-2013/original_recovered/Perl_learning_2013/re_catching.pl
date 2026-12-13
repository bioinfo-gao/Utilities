#!/usr/bin/perl
$_="Hello there, yabba dabba xyabbadoo";
if (/\s(\w+),/){
   print ("the word is $1! \n");
}
if (/(\S+) (\S+), (\S+)/){
   print ("the words are $1 $2 $3! \n");
}

