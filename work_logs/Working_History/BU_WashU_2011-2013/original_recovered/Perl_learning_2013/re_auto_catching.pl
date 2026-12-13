#!/usr/bin/perl
$_="Hello there, yabba dabba xyabbadoo";
if (/\s(\w+),/){
   print ("the word is $1! \n");
} 
if (/\s(\w+),/){
    print ("the actual catching is \"$&\" ! \n");
}
if (/\s(\w+),/){
    print ("the original whole string:  ($`)($&)($')! \n");
}

