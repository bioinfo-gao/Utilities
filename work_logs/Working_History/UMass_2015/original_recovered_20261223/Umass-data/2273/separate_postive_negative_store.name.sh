#!/usr/bin/bash

#get the alignment in positive chain, and store positive data 
cat output.psl | awk '$9=="+" {print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21}' > output+.psl

#get the alignment in positive chain, and store positive data 
cat output.psl | awk '$9=="+" {print  $9 }' >  output+name_only

#get the alignment in positive chain, and store positive data 
cat output.psl | awk '$9=="9" {print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21}' > output-.psl
