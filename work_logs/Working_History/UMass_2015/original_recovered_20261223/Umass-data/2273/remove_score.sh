#!/bin/bash

#remove score colume and keep the original psl format of 21 columes
cat output4_positive_chain.psl | awk '{print $1 "\t" $2 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_positive_chain_No_score.psl

#remore score colume and keep the original psl format of 21 columes
cat output4_negative_chain.psl | awk '{print $1 "\t" $2 "\t" $4 "\t" $5 "\t" $6 \
"\t" $7 "\t" $8 "\t" $9 "\t" $10 "\t" $11 "\t" $12 "\t" $13 "\t" $14 "\t" $15 "\t" $16 \
"\t" $17 "\t" $18 "\t" $19 "\t" $20 "\t" $21 "\t" $22}' > output4_negative_chain_No_score.psl
