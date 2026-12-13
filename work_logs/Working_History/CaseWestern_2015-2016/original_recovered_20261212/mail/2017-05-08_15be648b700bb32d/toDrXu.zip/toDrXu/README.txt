This fold contains the python and java codes for BBB prediction project 

1) I found several papers contain drug BBB permeability information (details in the bioinformatics paper),
total 213 drugs, most of them are drug name, but not CID.  Others with CID but no drug name

2) NIH has drug name-CID mapping information 
ftp://ftp.ncbi.nlm.nih.gov/pubchem/Compound/Extras/CID-Synonym-filtered.gz

Hence I found the CID for the drugs with known permeability and found the drug name with CID.

(note: some drugs have many names, usually the 1st one in the table are preferred name) 

3) The SIDER database contain drug side effects and indication information 
http://git.dhimmel.com/SIDER2/data/sider2-processed.txt

Based on the CID, I get all the side effects and indications 

4) Medical Dictionary for Regulatory Activitie (see the mdhier.asc file in Data folder) contains the grouping of 
side effects and indication.

According the file, I group the side effects and indications to different levels.
Through many trials, I found the 43 HLGT group under the Nervous System Disorders SOC and
Psychiatric Disorders SOC are most related to drug permeability.

Then I fetched all the drug side effects and indications in the 43 HLGT levels. If each PT level phenomena recorded under specific HLGT group, this specific HLGT feature is marked as one, if recorded twice, then the feature is marked as two, and so on.

Then I formed a big data matrix with drug CID with the 43 HLGT features, each feature value means the different PT recorded in this specific side effects or indication HLGT group. 

5) I then Split the drugs with 70% to 30% ratio, the 70% of drugs as training set, the rest as testing set (X 1000 times)
I use the Java Weka package for the training and testing. Get accuracy, AUC, and F-value.

6) For comparison, the chemical features used by Doniger et al. (2002) was used separately or combined with the side effects and indications features.