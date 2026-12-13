#!/usr/bin/perl
$string1="Hello there, yabba dabba xyabbadoo";
if ($string1=~/\s(\w+),/){
   print ("the word is $1! \n");
}
$string2="Hello there, yabba dabba xyabbadoo";
$string2=~s/Hello/HELLO/;
print ("the $String2 now is changed to  $string2 ! \n");

 
$string3="Hello there, yabba dabba xyabbadoo";
$string3=~s/abba/TTTT/g; #global substitution
print ("the $String3 now is changed to  $string3 ! \n");

