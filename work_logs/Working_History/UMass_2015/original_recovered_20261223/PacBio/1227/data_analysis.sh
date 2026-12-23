#!/bin/bash

# remove all ID, vacant and annotation lines, only leave data lines
cat output.psl | grep '^[0-9]' > output1.psl

# calculate the matching score and insert to table as read and matching quality
cat output1.psl | awk '{print $1 "\t" $2 "\t" 1-$2/$1 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 d"\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21}' > output2.psl

#get the totally match sequencing alignment, that means the score is 1
cat output2.psl | awk '$3>=1 {print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output3.psl

#get the alignment in positive chain, and store positive data 
cat output3.psl | awk '$10=="+" {print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_positive_chain.psl

#get the alignment in negative chain, and store negative data 
cat output3.psl | awk '$10=="-" {print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_negative_chain.psl

echo "The total number of perfect aligned read is: " $(wc -l output3.psl) >> statistics
echo "The total number of perfect aligned read in positive chain is: " $(wc -l output4_positive_chain.psl) >> statistics
echo "The total number of perfect aligned read in negative chain is: " $(wc -l output4_negative_chain.psl) >> statistics

---------------
cat output4_positive_chain.psl | awk '{print $1 "\t" $2 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_positive_chain_No_Score.psl

cat output4_negative_chain.psl | awk '{print $1 "\t" $2 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_negative_chain_No_Score.psl

