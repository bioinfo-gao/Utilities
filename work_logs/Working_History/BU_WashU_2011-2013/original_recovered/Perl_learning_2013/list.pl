#!/usr/bin/perl
#
@rocks=qw/bedrock slate lava/;
@tinys=();
@nums=0..9;
@stuff=(@rocks, goodeggg, egg, @rocks);
$dino="granite";
@querry=(@rocks,"xiaobao","lena", $dino);

print (@querry);
print "\n";
print ("@querry");
print "\n";
print (pop@querry);
print (pop@querry);
push @querry, "TEN";
push @querry, $dino;
print (shift@querry);
print "\n";
unshift (@querry, "emrald");
print (shift@querry);
print "\n";




