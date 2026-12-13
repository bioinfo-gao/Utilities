#!/usr/bin/perl
$_="yabba dabba doo";
$some_other="I want to get a rubber";
if ($some_other=~/\brubb/){
   print ("There is a \"rubb \" matched in binding string! \n");
}

print "do you like perl? \n";
if (<STDIN>=~/\byes\b/i){
   print ("You like perl! \n");
}

