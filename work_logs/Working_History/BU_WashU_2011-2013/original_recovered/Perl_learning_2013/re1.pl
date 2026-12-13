#!/usr/bin/perl
$_="yabba dabba xyabbadoo";
if (/abba/){
   print ("abba is matched! \n");
}
if (/(.)\1/){
   print ("some single character repeated is matched! \n");
}
if (/y(....) d\1/){
   print ("some 4 characters string is repeated! \n");
}
if (/y(.)(.)\2\1/){
   print ("some Palindromic sequence is found! \n");
}
if (/y((.)(.)\3\2) d\1/){
   print ("Palindromic sequence was found repeated! \n");
}

