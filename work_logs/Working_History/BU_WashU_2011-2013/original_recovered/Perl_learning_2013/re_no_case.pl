#!/usr/bin/perl
print "If you like the game";
chomp ($_=<STDIN>);
if (/yes/i){
   print ("You like the game! \n");
}elsif (/no/i){
   print ("You don't like the game! \n");
}else{
   print ("I don't undestand your opinion! \n");
}


