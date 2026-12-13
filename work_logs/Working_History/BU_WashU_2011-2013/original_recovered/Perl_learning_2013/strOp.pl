#!/usr/bin/perl
print 'This is good sample of concatenation'. "hello world\n";
print 'this is good sample of concatenation'x3 ."\n";
print 5x4,"\n";
print 5*4,"\n";
$meal = "Egg and Mike";
$name = "goodegg";
print "Zhen ate $meal as brakfirst\n";
print "Today Zhen ate 3  ${meal}s \n";
print "Zhen\'s \$meal belong to $name\n";
if ("Zhen ate " gt " as brakfirst"){
    print ("The string :", "Zhen ate is BIGer than  as brakfirst\n")
}

$is_bigger =  ("Zhen ate " gt " as brakfirst");
if ($is_bigger) {
    print ("The string :", "Zhen ate is larger than  as brakfirst\n")
}
else {
    print ("The string :", "Zhen ate is smaller than  as brakfirst\n")
}





