#! /usr/bin/perl

# The regular form
unless(system "date"){
    # 0 means, finished sucessfully
    print ("The date function performed sucessfully \n");
}

# a more understandful form
if ((system "date")==0){
    # 0 means, finished sucessfully
    print ("The date function performed sucessfully, and this form is easy to understand \n");
}

