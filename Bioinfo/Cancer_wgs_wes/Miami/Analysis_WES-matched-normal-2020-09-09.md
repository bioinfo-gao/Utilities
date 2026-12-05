# Analysis of WES for mutation detection 

### with GATK4 tool kit, annovar and meftools

#### *Zhen Gao*

### 2019-10-22



# 1. Introduction

## 1.1 WES-seq Overview :

Whole exome sequencing (**WES**) or **Exome sequencing** is a technique for sequencing all protein-coding region of genes in a genome (known as the exome). 

This assay consists of **two steps** before bioinformatics data analysis: 

* The first step is to select the subset of DNA that encodes proteins (exons).  Humans have about 180,000 exons, constituting about **1% of the human genome**, or approximately **30 million base pairs**. 

* The second step is to sequence the exonic DNA through high-throughput DNA sequencing.

  

**The goal of this assay** is to identify genetic variants which alter protein sequences at a **much lower cost** than **whole-genome sequencing (WGS)**.  

These protein sequences variants can be responsible for both Mendelian and common polygenic diseases, such as Alzheimer's disease.

WES has been applied both in academic research and clinical diagnostic.



Generally step-notes in :

/data/ZG/Sophia_George/code/critical-steps/my-RBA-seq5-short-for-method-section-2019-10-21.txt



## 1.2. Comparison with Other Alternative Approaches :

**Microarray-based genotyping**

Microarrays based hybridization probes cannot be used to identify unexpected genetic changes. 

**Whole-genome sequencing (WGS)**

* WGS can also cover the remaining **99%** of the human genome. 

* WGS can identify the structural and non-coding variants. 

* WGS is at least **20 times more expensive** compared to WES. 

* WGS is rarely performed in clinical context due to the high costs in present. 

  

**WES** may be the **most cost effective approach** in the sense of identified rare variants into the clinic and interpret the results to provide a clinical diagnosis indicates with current knowledge in genetics.



## 1.3. WES-seq sample preparation :

**General Introduction:** 

https://www.jianshu.com/p/49d035b121b8 (In Chinese)

https://bio-protocol.org/bio101/e2805

https://genestack-user-tutorials.readthedocs.io/tutorials/WES_data_analysis/

<https://galaxyproject.github.io/training-material/topics/variant-analysis/tutorials/exome-seq/tutorial.html>



### Target-enrichment strategies :

Target-enrichment strategies needs selectively capture genomic regions prior to sequencing.  

**Array-based hybrid capture :**  

* Microarrays contain single-stranded oligonucleotides fixed to the surface. Double-stranded genomic DNA is sheared to fragments, which are processed for hybridization to oligos on the microarray.  The desired binding fragments are then eluted and amplified using PCR.

Some vendors and products: Roche NimbleGen, Agilent Capture Array. 

**In-solution capture :**

* A pool of beads are binded with custom synthesized  oligonucleotides (probes) for hybridization to the  fragmented genomic DNA sample.  The beads carrying target DNA fragments can then be pulled down. Afterwards, the genomic fragments were detached from beads for selective DNA sequencing.

This method was developed to improve the efficiency of hybridization capture target-enrichment method. 



## 1.4. Consideration in WES-seq Experimental Design  :

* **Replicates**: the more the better

* **Input Controls**: 

  1. No control : use database (e.g gnomAD or the 1000 Genomes Project) as control
  2. Normal healthy people as control
  3. The normal samples in the matched tumor-normal tissue pair

* PCR amplification: as few cycles as possible

* **Sequencing depth !** : Enough depth is important for number and reliability of the called mutations

* Sequencing mode: paired-end preferred

  

# 2. Get the WES-seq FASTQ Data & Experimental Design From Biologist :

1. Get the experiment design and sequencing-sample-name / experimental-sample-name **matching table**.

2. Get data (fastq files) from biologist.

   Install basemount from <https://help.basespace.illumina.com/articles/descriptive/introduction-to-basemount/> In our case, use the following codes like:

   =========== 2020-05-28 added

   Conda multiqc installation
   
   **(1) $ conda activate**
   
   ##### (2) $ conda install -c bioconda multiqc
   
   **(3) cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Formatted/qc.    #your dir with fastqc html results**
   
   **(4) multiqc   .**
   
   =========
   
   ```bash
   mkdir /data/ZG/BaseSpace_ZG
   cd /data/ZG/
   mkdir BaseSpace_ZG     # need only once
   basemount BaseSpace_ZG
   
   mkdir -p /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA
   ...
   cp -r /data/ZG/BaseSpace_ZG/Projects/2019-08-07-Alejandro-Moro-Treg/Samples/2019-08-07-Treg-01/Files/  data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files
   
   cd /data/ZG/WES/project_name/xyz/
   rename _001 '' *.gz .       #### Change xxx_R2_001.fastq.gz to xxx_R2.fastq.gz
   
   # 2.1) code edited for BBSR server, originally from James Ban
   Rscript /data/ZG/Programs/job/QCwPreprocessing_BBSR.R \
   	--indir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA
   # 1.Raw data moved to /RAW folder
   # 2.Fastq.gz are unzipped and multiple lanes are combined to /Formmated/ folder
   # 3.Qualtity assessment using fastqc and output results stored at ../QC folder
   
   # 2.2) run multiqc
   cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Formatted/qc
   
   multiqc .
   
   # the output multiqc_report.html is very elegant and comprehensive
   ```
   



3. Get Sample table from biologist and add the table such as "template_sample_table_test_full1.csv"

   ```bash
   mkdir /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/sample_table/
   
   vim /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/sample_table/
   template_sample_table_test_full1.csv
   ```

   

# 3. GATK4 & mutect2 WES-seq pipeline ---- Upstream Analysis :    

**Some reference about GATK and Mutect2** 

https://software.broadinstitute.org/gatk/documentation/article?id=11136
https://software.broadinstitute.org/gatk/documentation/tooldocs/4.beta.1/org_broadinstitute_hellbender_tools_walkers_mutect_CreateSomaticPanelOfNormals.php
https://support.sentieon.com/appnotes/arguments/



**The GATK resource bundle**

<https://software.broadinstitute.org/gatk/download/bundle>



## 3.1. Convert fastq to unaligned BAM (uBAM) files : 

Note:  disk space might be **Exhausted**  in this step

```bash
# note: the out_put_dir is specificed in the above sample table (Step 2.3) 
# "template_sample_table_test_full1.csv" in the column "output_path":

/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Formatted/uBAM
```

```bash
# (1)In theory we can run the following script, but it ==== EXHAUST ==== disk space
# (2)Use "picard" to convert FASTQ files to unaligned BAM (uBAM) 
# (3)This uBAM format allows metadata to be attached to reads for data management.

./data/apps/wes/run_bbsr_NGS_pip_convertFASTQ_ver1.0.r   \
--indir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Formatted  \
--sample_table=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FAles/DATA/          \ sample_table/template_sample_table_test_full1.csv
```

```bash
# Hence, I use the following two script rto run file ONE by ONE: 
# quite quick, each sample about 7 mimutes, and protect the diskspace 
# in addition, automatic set running cores = 8 is set in script for loop of more than 100 smaples   
# 3.1.1) ==> this step split the table with all samples into mini table for one sample
/data/ZG/Sophia_George/code/critical-steps/split_to_single_file_info.R

# 3.2.2) Call ./data/apps/wes/run_bbsr_NGS_pip_convertFASTQ_ver1.0_with_value_ZG.r
# (A) This _ZG modified version automatically set reads to be pair-end. 
# (B) This _ZG modified version automatically set 8 cores numbers for each sample
/data/ZG/Sophia_George/code/critical-steps/run_step1_for_each_file.bash 
```



## 3.2 Run BWA-MEM alignment:

The following script run BWA-MEM with wdl, the program exhaust **memory**, with the error message:

```bash
# There is insufficient memory for the Java Runtime Environment to continue.
# Cannot create GC thread. Out of system resources
# An error report file with more information is saved as:
```

Hence, I split all files to 6 groups, each sample took about 20 min with 8 cores, each spited sample subgroup were run with 24 cores:

```bash
# the "_ZG" version automatically set 24 cores numbers
# the "wdl_input_template_gatk4.hg38.wes.json" were replaced by
# ===> "preprocessing_input_template_gatk4.hg38.wes.json" <===

./data/apps/wes/run_bbsr_NGS_pip_wes_ver1.0_ZG.r  \ 
--sample_table=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/
sample_table/template_sample_table_test_group1.csv   # group1
--outdir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/out_align1

sample_table/template_sample_table_test_group2.csv   # group2
sample_table/template_sample_table_test_group3.csv   # group3
sample_table/template_sample_table_test_group4.csv   # group4
sample_table/template_sample_table_test_group5.csv   # group5
sample_table/template_sample_table_test_group6.csv   # group6
```



### 3.2.1  Condition 1 ----- With healthy (or benign) people  control:

========https://gatk.broadinstitute.org/hc/en-us/articles/360035890631-Panel-of-Normals-PON-

============= 2020-09-10

A Panel of Normal or PON is a type of resource used in somatic variant analysis. Depending on the type of variant you're looking for, the PON will be generated differently. What all PONs have in common is that (1) they are made from normal samples (in this context, "normal" means derived from healthy tissue that is believed to not have any somatic alterations) and (2) their main purpose is to capture recurrent technical artifacts in order to improve the results of the variant calling analysis.

As a result, the most important selection criteria for choosing normals to include in any PON are the technical properties of how the data was generated. It's very important to use normals that are as technically similar as possible to the tumor (same exome or genome preparation methods, sequencing technology and so on). Additionally, the samples should come from subjects that were young and healthy to minimize the chance of using as normal a sample from someone who has an undiagnosed tumor. Normals are typically derived from blood samples.

There is no definitive rule for how many samples should be used to make a PON (even a small PON is better than no PON) but in practice we recommend aiming for a **minimum of 40**.

At the Broad Institute, we typically make a standard PON for a given version of the pipeline (corresponding to the combination of all protocols used in production to generate the sequence data, starting from sample preparation and including the analysis software) and use it to process all tumor samples that go through that version of the pipeline. Because we process many samples in the same way, we are able to make PONs composed of hundreds of samples.

===================== 2020-09-10



(1) Prepare samples-table with PON mark

```bash
# note prepare 4 table or 2 table, 
# normal and tumor table can be merged with PON marked with "yes"/"no"

# under this dir
/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/sample_table/

SampleINFO_pon_P_normal.csv
SampleINFO_pon_T_normal.csv
template_sample_table_test_P_tumors.csv
template_sample_table_test_T_tumors.csv
```



Edit  .profile file under your ~ :

```bash
# Edit your .profile  
# replace RSTUDIO_WHICH_R=/usr/bin/R with 
RSTUDIO_WHICH_R=/data/apps/wes/miniconda2/envs/wes_pip_gatk4.1.1.0_ver1.0/bin/R
```



(2) Pre-process each normal control samples:  This step quite slow, takes about 4.5 h

```bash
# prepare panel of normal (PON) 
# 3.2.2.1) run individual normal

# this is for normal(benign) samples from cutted human Tissue:
# Produce PON
# about 4.5 hour
./data/apps/wes/backup-ZG/run_bbsr_NGS_pip_wes_PON2_ver1.0.r   \
--sample_table=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/
sample_table/SampleINFO_pon_T_normal.csv 
--outdir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/T_pon

# this is for normal(benign) samples from swap:
# Produce PON
# about 4.5 hour
./data/apps/wes/backup-ZG/run_bbsr_NGS_pip_wes_PON2_ver1.0.r   \
--sample_table=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/
sample_table/SampleINFO_pon_P_normal.csv 
--outdir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/P_pon 
```



(3) Combine each normal(or benign) controls into panel of normal (PON) :  


```bash
# merge indiviual PON to a combined PON
gatk SelectVariants                                                            \
-R /data/Genome_Ref/Homo_sapiens/UCSC/hg38/Sequence/BWAIndex/gatk/
Homo_sapiens_assembly38.fasta                                                  \
-V gendb:///data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/back_pon/
P_pon_back/PoN_12normals_db                                                    \ 
-O /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/P_pon/
combined.g.vcf
```



## 3.3 Produce MUT for each tumor samples :

mutect2 in gatk4

https://software.broadinstitute.org/gatk/documentation/tooldocs/4.beta.4/org_broadinstitute_hellbender_tools_walkers_mutect_Mutect2.php

mutect2 in gatk3

https://software.broadinstitute.org/gatk/documentation/tooldocs/3.8-0/org_broadinstitute_gatk_tools_walkers_cancer_m2_MuTect2.php

## Overview

Mutect2 call somatic short variants, both SNVs and indels, via local assembly of haplotypes

Mutect2 calls somatic single nucleotide (SNV) and insertion and deletion (indel) variants. The caller combines the DREAM challenge-winning somatic genotyping engine of the original MuTect ([Cibulskis et al., 2013](http://www.nature.com/nbt/journal/v31/n3/full/nbt.2514.html)) with the assembly-based machinery of [HaplotypeCaller](https://www.broadinstitute.org/gatk/documentation/tooldocs/org_broadinstitute_gatk_tools_walkers_haplotypecaller_HaplotypeCaller.php). Although we present the tool for somatic analyses, it may also apply to other contexts.



the current 4 main stream software for mutation calling

GATK (mutect2 and haplotypeCaller), varScan2, bcftools, and FreeBayes

(<https://cloud.tencent.com/developer/article/1054601>)

![4mutation-caller](/media/code_12T/Dropbox/BBSR_P/The-guidelines-of-WES-mutation-detection/4mutation-caller.jpeg)

### How GATK4 Mutect2 differs from GATK3 MuTect2

**Unchanged**: 

Neither tool versions call on seeming loss of heterozygosity (LoH) events. To detect LoH, see the Copy Number Variant (CNV) and AllelicCNV workflows.

**Changed**:

**(i)** The filtering functionality is now a separate tool called FilterMutectCalls. To filter further based on sequence context artifacts, additionally use FilterByOrientationBias.

**(ii)** If using a known germline variants resource, then it must contain population allele frequencies, e.g. from gnomAD or the 1000 Genomes Project. The VCF INFO field contains the **allele frequency (AF) tag**. 

**(iii)** To create the panel of normals (PoN), call on each normal sample using Mutect2's tumor-only mode and then use GATK4's **CreateSomaticPanelOfNormals**. This contrasts with the GATK3 workflow, which uses an artifact mode in MuTect2 and **CombineVariants** for **PoN creation**. 

In GATK4, omitting filtering with FilterMutectCalls achieves the same artifact mode.

**(iv)** Instead of using a maximum likelihood estimate, GATK4 Mutect2 marginalizes over allele fractions. GATK3 MuTect2 directly uses allele depths (AD) to estimate allele fractions and calculate likelihoods. In contrast, GATK4 Mutect2 factors for the statistical error inherent in allele depths by marginalizing over allele fractions when calculating likelihoods.

**(v)** GATK4 Mutect2 recommends including contamination estimates with the -contaminationFile option from CalculateContamination, which in turn relies on the results of GetPileupSummaries.



### How Mutect2 works compared to HaplotypeCaller

Overall, Mutect2 works similarly to HaplotypeCaller, but with a few key differences.

**(i)** GVCF (Genomic VCF) calling is a feature of HaplotypeCaller not a feature of Mutect2. 

(https://gatkforums.broadinstitute.org/gatk/discussion/4017/what-is-a-gvcf-and-how-is-it-different-from-a-regular-vcf)

**(ii)** HaplotypeCaller relies on a **fixed ploidy assumption** to inform its genotype likelihoods that are the basis for genotype probabilities (PL), **Mutect2** allows for varying ploidy in the form of allele fractions for each variant. Varying allele fractions is often seen within a tumor sample. 

**(iii)** Mutect2 also differs from the HaplotypeCaller in that it can apply various prefilters to sites and variants depending on the use of  

* a **matched normal** (--normalSampleName), 
* a **panel of normals** (PoN; --normal_panel) and/or 
* a **common population variant resource** containing allele-specific frequencies (--germline_resource). 

If provided, Mutect2 uses the 

(1) PoN to **filter sites** and the 

=============================================== 2020-09-09

(2) germline resource and matched normal to **filter alleles**. 

================================================

**(iv)** Mutect2's default variant site annotations differ from those of HaplotypeCaller. See the --annotation parameter description for a list. 

**(v)** Finally, Mutect2 has additional parameters not available to HaplotypeCaller that factor in the decision to reassemble a genomic region, factor in likelihood calculations that then determine whether to emit a variant, or factor towards filtering. These parameters include the following and are each described further in the arguments section.



Main known germline variants resources,  they contain population allele frequencies : 

**gnomAD**  

**1000 Genomes Project**

--germline_resource :  a common population variant resource containing allele-specific frequencies 

```bash
 --germline_resource af-only-gnomad.vcf.gz # or 1000g2015aug the 1000genomes-Augest-2015
 --dbsnp dbSNP.vcf           # optional, needs explore
 --cosmic COSMIC.vcf         # otpional, needs explore
```









~~~~bash
./data/apps/wes/run_bbsr_NGS_pip_wes_MUT_ver1.0_ZG.r # ncores_input = 36
--sample_table=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/
sample_table/template_sample_table_test_T_tumors.csv \
--vcf_pon=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/T_pon/
combined.g.vcf                                      \
--outdir=/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Tvar/
filtered_vcf
~~~~



one example 

/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Pvar/filtered_vcf/P_HG1.hg38_gatk_filtered.vcf



#CHROM	POS	ID	REF	ALT	QUAL	FILTER	
chr1	      943991	.	G	     A	     .	    germline_risk	



INFO	

CONTQ=93;DP=34;ECNT=1;GERMQ=0;MBQ=30,30;MFRL=161,175;MMQ=60,60;MPOS=37;POPAF=3.05;SAAF=0.455,0.384,0.467;SAPP=0.010,0.101,0.889;TLOD=38.00	

FORMAT	 P_HG1

GT:AD:AF:DP:F1R2:F2R1	0/1:16,14:0.469:30:6,3:10,11



- **GT** : The genotype of this sample at this site.
  For a diploid organism:

  - 0/0 - the sample is homozygous reference
  - 0/1 - the sample is heterozygous, carrying 1 copy of each of the REF and ALT alleles
  - 1/1 - the sample is homozygous alternate

  

- **AD **:  the **unfiltered allele depth** of reads that support **each of the reported alleles**.  (including reads that did not pass the variant caller’s filters) 

- **AF** :  Allele Frequency

- **DP** is the **filtered depth** of  reads that support **sum of of the reported alleles**.  the DP might not equal to the sum of AD values

**F1R2** means either (the read mapped to the **forward strand** and was read 1 of the pair) or (the read mapped to the **reverse strand** and was read 2 of the pair). (https://gatkforums.broadinstitute.org/gatk/discussion/23703/errors-in-mutect2-ad-f1r2-and-f2r1-counts)

**Note by ZG**, the (6+3) + (10+11) = 30,  looks consistent with AD/DP 





https://software.broadinstitute.org/gatk/documentation/tooldocs/3.8-0/org_broadinstitute_gatk_tools_walkers_haplotypecaller_HaplotypeCaller.php

GATK **HaplotypeCaller** is capable of calling SNPs and indels simultaneously via local de-novo assembly of haplotypes in an active region. 

This algorithms used to calculate variant likelihoods is not well suited to extreme allele frequencies (relative to ploidy) so its use is **NOT recommended** for **somatic (cancer) variant discovery**. For that purpose, use **MuTect2** instead.

HaplotypeCaller may be used for regular **RNAseq** or DNAseq



http://www.bio-info-trainee.com/641.html

第12列是测序深度，一般要大于============20=============2020-09-09 emphysis

====================================================



The mutect4 produced vcf format is v4.2, the specification

https://github.com/samtools/hts-specs



###### Generally VCF format interpretation :

https://gatkforums.broadinstitute.org/gatk/discussion/1268/what-is-a-vcf-and-how-should-i-interpret-it



# 4. Annoatation by annovar:

(Annovar might be the most popular one the current, the alternative includes VEP and snpEFF)



General Introduction:

http://annovar.openbioinformatics.org/en/latest/user-guide/download/#-for-gene-based-annotationhttps://gatkforums.broadinstitute.org/gatk/discussion/1268/what-is-a-vcf-and-how-should-i-interpret-it

Also see the file /Dropbox/Typra-Markdown/Tutorial from Biotrainee
and read the file in our BBSR server /data/ZG/Sophia_George/code/critical-steps/note_for_annovar1 for installation and test

(1) Prepare annovar software 

* Register with ".edu" email in http://www.openbioinformatics.org/annovar/annovar_download_form.php

Thank you for filling out ANNOVAR registration form!
User Name: Zhen Gao
User Email: zxg161@miami.edu
User Institution: university of Miami
User IP: 129.171.150.185
User Host: 129.171.150.185

* Then download annovar through the link in email: 

  wget the_link_in_the_Email



(2) Download annotation databases: 

Goto following websites  to check the available annovar database for human 38 and tutorial

http://194.226.21.15/Annovar_db/human_hg38/
http://annovar.openbioinformatics.org/en/latest/user-guide/download/#-for-gene-based-annotation             http://annovar.openbioinformatics.org/en/latest/user-guide/input/  

There are multiple database to download , the annotation databases includes for hg38:



其实并不一定需要vcf文件，软件需要的只是染色体加上坐标即可，对于我们的vcf格式的变异文件， 软件通常会进行一定程度的格式化之后再进行注释。这里的注释主要有三种方式，分别是：

- [基于基因的注释](http://annovar.openbioinformatics.org/en/latest/user-guide/gene/),`exonic,splicing,ncRNA,UTR5,UTR3,intronic,upstream,downstream,intergenic`
- [基于区域的注释](http://annovar.openbioinformatics.org/en/latest/user-guide/region/), `cytoBand,TFBS,SV,bed,GWAS,ENCODE,enhancers, repressors, promoters`
- [基于数据库的过滤](http://annovar.openbioinformatics.org/en/latest/user-guide/filter/),`dbSNP,ExAC,ESP6500,cosmic,gnomad,1000genomes,clinvar`

https://www.jianshu.com/p/49d035b121b8



This pages contains all short introduction of all database

<http://annovar.openbioinformatics.org/en/latest/user-guide/filter/>

####

optional 使用 Variant Effect Predictor (VEP) 对所有遗传变异进行注释。过滤掉 **dbSNP 数据库**和千人基因组计划数据库中**已知的 SNP。**

应用 OMIM 数据库(<http://omim.org/>)查询蛋白 的结构及功能。利用 **SIFT ，PolyPhen-2 以及 PROVEAN 软件**, 预测 SNV 对蛋白质功能的影响 程度，

仅当 3 种软件均预测同一遗传变异对蛋白质 的功能影响较大时，才认定该遗传变异具有高危害 性。

利用 PROVEAN 软件 预测 Indel 对蛋白质功 能的影响。



(*****) means suggested by Zhen Gao

* **RefSeq (*)**:           The FASTA sequences for all annotated transcripts

* **Cytoband (*)**:      The cytobands for hg38

* **exac03 (*)**:           The exome allele frequency data  from Exome Aggregation Consortium (ExAC)(v0.3) 

  ExAC_* columns represent allele frequency in all/ sub-populations in ExAC data set

* **dbnsfp30a (*)**	:  dbNFSP version 3.0a: dbNSFP is an annotation database for non-synonymous SNPs

  <http://varianttools.sourceforge.net/Annotation/dbNSFP> 

  dbnsfp30a:  already includes SIFT, PolyPhen2 HDIV, PolyPhen2 HVAR, LRT, MutationTaster, MutationAssessor, FATHMM, MetaSVM, MetaLR, VEST, CADD, GERP++, DANN, fitCons, PhyloP and SiPhy scores, but **ONLY on coding variants**,  these independent softwares might not needed if research focus on coding varaiant. 

* **avsnp147(*)** : an abbreviated version dbSNP version 147

* whole-exome SIFT  SIFT and PolyPhen are the two most commonly used algorithms for predicting if a SNP has a (generally negative) effect on protein structure (<https://www.biostars.org/p/121218/>)

* PolyPhen2 HDIV    

* PolyPhen2 HVAR 

* LRT

* MutationTaster

* MutationAssessor 

* FATHMM 

* MetaSVM,

* MetaLR, 

* VEST, 

* CADD, 

* GERP++, 

* DANN, 

* fitCons, 

* PhyloP 

* SiPhy scores from dbNSFP (v3.0a)



annovar quick start

<http://annovar.openbioinformatics.org/en/latest/user-guide/startup/>



```bash
tar -zxf annovar.latest.tar.gz 
cd annovar/
mkdir humandb
cd humandb/

dir=/data/ZG/Programs/Perl/annovar
humandb=/data/ZG/Programs/Perl/annovar/humandb/ 

# mkidr D_avinput
$dir/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar refGene   $humandb
$dir/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar exac03    $humandb 
$dir/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar avsnp147  $humandb 
$dir/annotate_variation.pl -buildver hg38 -downdb -webfrom annovar dbnsfp30a $humandb
$dir/annotate_variation.pl -buildver hg38 -downdb  cytoBand                  $humandb
```



(3) Convert filter_vcf to anovar format:

(4) Annotate the vcf files :

reference: 

https://www.jianshu.com/p/49d035b121b8
http://annovar.openbioinformatics.org/en/latest/user-guide/startup/
https://www.jianshu.com/p/49d035b121b8

My code: 

/data/ZG/Sophia_George/code/critical-steps/run_annovar7.bash



In the header part of each _filtered.vcf:

DP             : Description="Approximate read depth; some reads may have been filtered"
ECNT        :  Description="Number of events in this haplotype"
GERMQ    : Description="Phred-scaled qualities that alt allele are not germline variants"

**note the 8th column** of the  D_avinput/$BN.avinput files is the depth of sequencing in this position (**DP**), generally it **should be larger than 20.

In the sample  P_HG1.hg38_gatk_filtered.vcf, there a 9910 vcf , 7094 have DP >=20,   or **28.4%** of the lines might need to be removed. 



**note the 9th column** of the  D_avinput/$BN.avinput files is the (**GERMQ**), I don't know how to use it  yet



However, the following source , says that  generate the `ex2.avinput` as output file. The 3 extra columns are zygosity status (e.g.  hom,  het )

genotype quality (GQ)

read depth (DP).

http://annovar.openbioinformatics.org/en/latest/user-guide/input/

one example: 

/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Tvar/filtered_vcf/D_avinput/T_HG1.hg38_gatk.avinput 

*head part*

chr1	943991	943991	G	A	het	.	11	0
chr1	964548	964548	G	C	unknown	.	2	0
chr1	964557	964558	GG	TC	unknown	.	2
chr1	972296	972296	A	T	het	.	10	0







after annotation, the results like /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Tvar/filtered_vcf/annot_output/annotation_T_HG1.hg38_gatk.hg38_multianno.csv



More than 70 columns, each columns have specially meaning

**The results of the annotation-- Column explain :**

https://brb.nci.nih.gov/seqtools/colexpanno.html



<http://annovar.openbioinformatics.org/en/latest/user-guide/startup/>

The output file contains multiple columns. The first a few columns are your input column. Each of the following columns corresponds on one of the "protocol" that user specified in the command line. The Func.refGene, Gene.refGene, GeneDetail.refGene, ExonicFunc.refGene, AAChange.refGene columns contain various annotation on how the mutations affect gene structure. The Xref.refGene column contains cross-reference for the gene; in this case, whether a known genetic disease is caused by defects in this gene (this information was suffplied in the `example/gene_xref.txt` file in the command line). For the next a few columns, the ExAC* columns represent allele frequency in all the samples as well as sub-populations in the Exome Aggregation Consortium data sets, while the avsnp147 means the SNP identifier in the dbSNP version 147. The other columns contains prediction scores for non-synonymous variants using several widely used tools, including SIFT scores, PolyPhen2 HDIV scores, PolyPhen2 HVAR scores, LRT scores, MutationTaster scores, MutationAssessor score, FATHMM scores, GERP++ scores, CADD scores, DANN scores, PhyloP scores and SiPhy scores and so on.





We can examine the command line in greater detail. The `-operation` argument tells ANNOVAR which operations to use for each of the protocols: `g` means gene-based, `gx` means gene-based with cross-reference annotation (from `-xref` argument), `r`means region-based and `f` means filter-based. If you do not provide a xref file, then the operation can be `g` only. You will find details on what are gene/region/filter-based annotations in the other web pages. Sometimes, users want tab-delimited files rather than comma-delimited files. This can be easily done by removing `-csvout` argument to the above command.









<http://varianttools.sourceforge.net/Annotation/dbNSFP>

<https://brb.nci.nih.gov/seqtools/colexpanno.html>

```
Field:                  SIFT_score
Comment:                SIFT score, If smaller than 0.05, it is predicted as "D(amaging)";   otherwise as "T(olerated)".

Field:                  SIFT_score_converted
Comment:                SIFTnew=1-SIFTori. The larger the more damaging.


Field:                  Polyphen2_HDIV_score
Comment:                the corresponding prediction is "probably damaging" if it is in [0.957,1]; 
                        "possibly damaging" if it is in [0.453,0.956];
                        "benign" if it is in [0,0.452]. 
```





```bash
dir=/data/ZG/Programs/Perl/annovar
humandb=/data/ZG/Programs/Perl/annovar/humandb/ 

# make and cd the 4 dirs
# cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Pvar
# cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Tvar
# cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Benigh_P        # cd /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Benigh_T           
mkdir filtered_vcf # for eacg of the above dirs

gunzip *.vcf.gz

mv *_filtered.vcf  filtered_vcf

cd filtered_vcf
mkdir D_avinput
mkdir annot_output

for file in /data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Benigh_T/filtered_vcf/*.vcf  
do
    if [[ -f $file ]]; then
        echo $file
        BN=$(basename $file _filtered.vcf) 
        echo $BN
        # prepare ANNOVAR simple text-based input format
        $dir/convert2annovar.pl -format vcf4old $file  \
        1> D_avinput/$BN.avinput                       \ # see line (K)
        2>/dev/null 
# note the 8th column** of the  D_avinput/$BN.avinput files is the depth of sequencing  in this position, generally it should be larger than 20

        # Annotate the vcf files :
        $dir/table_annovar.pl    
        D_avinput/$BN.avinput                                             \ # line(K)
        $humandb -buildver hg38                                           \
        -out ./annot_output/annotation_$BN                                \
        -remove -protocol refGene,cytoBand,exac03,avsnp147,dbnsfp30a      \
        -operation gx,r,f,f,f -nastring . -csvout -polish                 \
        -xref /data/ZG/Programs/Perl/annovar/example/gene_fullxref.txt
    fi
done

```



(5) After annotation, merge the vcf and annotation to form final annotated vcf files with 
/data/ZG/Sophia_George/code/critical-steps/merge_annotation_loop2.R

```bash
# (1) crtitical step 1, merge vcf with annotation
vcf_annot = merge(data_vcf, data_annot, by.x = c("CHROM", "POS"), \
by.y = c("Chr", "Start"), all.x = TRUE)
 
# (2) crtitical step 2, choose the passed varient only  
passed_vcf_annot = vcf_annot[which(vcf_annot$FILTER == "PASS"),]           
```



# 5. maftools for visualization and statistics  

A general tutorial

https://galaxyproject.github.io/training-material/topics/variant-analysis/tutorials/exome-seq/tutorial.html 

A good tutorial for maftools

https://bioconductor.org/packages/release/bioc/vignettes/maftools/inst/doc/maftools.html 

https://bioconductor.org/packages/release/bioc/vignettes/GenVisR/inst/doc/Intro.html      # GenVisR

https://bioconductor.org/packages/release/bioc/vignettes/maftools/inst/doc/maftools.R
https://www.researchgate.net/figure/Waterfall-plots-of-the-best-percent-change-in-the-sum-of-the-longest-tumor-diameter_fig1_256611208  #  waterfall plot



**My code:**

/data/ZG/Sophia_George/code/critical-steps/meftools_for_my_data10.R

The summary and statistics of mutations were performed with maftools(v2.0.0)

there are is a summary plot for each sample (for the mutation types/frequencies, and the top 10
most frequent changed oncogenes) 



##### There are 4 summary plots for each cohort: 

1) A summary plot for all samples
2) The most consistent oncogene changes across most/all samples:
3) The percentage and ratio of snv changes
4) The association/interaction among the oncogene mutations

##### Summary tables:

5) general_mutation_statistics.csv
6) gene_mutation_statistics.csv
7) variant_per_sample.csv
8) variant.type.summary.csv
9) variant_classification_summary.csv



example results are in the folder:

/Dropbox/BBSR_P/2019/George_Sofia/MoveToBox



![annot](/home/zxg161/Documents/annot.png)



## 5.3 In house code for mutation statistics and boxplots

```bash
#### call Jaccard similarity in R for all samples #### 
/data/ZG/Sophia_George/code/critical-steps/mutation_statistics1.R
# (save plot in backup folder)

#### calculate_mutation_burdon4.R R for all samples ####
#### two method, (1) total mutation numbers,  (2)number of mutated genes  ####
/data/ZG/Sophia_George/code/critical-steps/backup/calculate_mutation_burdon4.R
```





### 3.2.2 Condition 2 ----- No normal healthy people as control:

/data/apps/wes/run_bbsr_NGS_pip_wes_MUT_no_control_By_ZG.r

**Make following changes :**

(1) Edit the following two lines and input your "path/samples"  

```bash
sample_table = "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/ \
sample_table/SampleINFO_pon_P_normal.csv"  #### edit here, input your "path/samples"
outdir   = "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/ \
Benigh_P/filtered_vcf"                     #### edit here, input your "path/samples"
```



(2) Choose the benign samples used as PON controls 

```bash
# choose only benigh samples   #### reversed 2019-09-09
sample_table = sample_table[which(sample_table$PoN=="YES"), ] #### reversed 2019-09-09
```



(3) comment out the line with "pon" as there is no pon control

```bash
# vcf_pon=paste("-pon", vcf_pon),  #### commented this line out

# this panel of normals can be a useful (optional) input to help filter out commonly seen sequencing noise that may appear as low allele-fraction somatic variants.
```



(4) automatically set 48 cores

```bash
ncores_request = as.numeric(48)                          ####### 2019-09-09
```



/data/ZG/Sophia_George/code/critical-steps/bash run_annovar7.bash  

#same as the script with normal controls



/data/ZG/Sophia_George/code/critical-steps/merge_annotation_loop2.1.R

change the input files of your project:

```bash
# edit (1)
Project = paste0("Sophia_vcf_", Date)
# edit (2)
Sophia_dir  <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA"
# edit (3)
filtered_vcf_path <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/ \
DATA/Benigh_T/filtered_vcf/"
# edit (4)
filtered_data_annot_path <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/ \ FASTQ_Files/DATA/Benigh_T/filtered_vcf/annot_output/"
# edit (5)
Out_dir_all_vcf    = paste0(Sophia_dir, "/Result/", Project, "/Benigh_T/All_vcf")
# edit (6)
Out_dir_passed_vcf = paste0(Sophia_dir, "/Result/", Project, "/Benigh_T/Passed_vcf")

```



/data/ZG/Sophia_George/code/critical-steps/meftools_for_my_data13-3.R

change following lines

```bash
Project = paste0("Sophia_vcf_plot", Date)
Sophia_dir               <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA"
tsv_dir                  <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/TSV_data/tsv-09-09/"
dir.create(tsv_dir, showWarnings = T, recursive = TRUE)

# part P ===========================
filtered_data_annot_path <- "/data/ZG/Sophia_George/WES_Endometrial_CA_JayWeiss/FASTQ_Files/DATA/Result/Sophia_vcf_2019-05-21/P/Passed_vcf/"
Out_dir_individual_plot    = paste0(Sophia_dir, "/Result/", Project, "/P/HG/individual_plots")
Out_dir_summary_and_plot = paste0(Sophia_dir, "/Result/", Project, "/P/HG/summary_and_plots")
```





### 3.2.3 Condition 3 ----- With matched normal-tumor pair:



```bash
gatk-launch --javaOptions "-Xmx4g" Mutect2 \
   -R ref_fasta.fa \
   -I tumor.bam \
   -tumor tumor_sample_name \
   -I normal.bam \
   -normal normal_sample_name \  ## tumor matched normal control !!!!
   # --normal_panel pon.vcf.gz \ ## if matched normal included, the pon should NOT used
   --germline_resource af-only-gnomad.vcf.gz \
   --normal_panel pon.vcf.gz \
   -L intervals.list \
   -O tumor_matched_m2_snvs_indels.vcf.gz
```





# 6. Summary: 

- ### (1) Depth(!)  

- ### (2) GATK4 is widely used, optimized for variant calling for both germline and cancer genome analysis

  There 3 conditions depends on controls

  1. No control
  2. Panel of normal
  3. Tumor-normal pair 

  

- ### (3) The mutations need annotation, 

  1.  select the annotation database
  2.  Pay attention to the passed mutations and SNP

  #### 

- ### (4) statistics and visualization 

  

  ### 



## 7. further topics : 



1. workflow to simply call differences in two samples    (https://software.broadinstitute.org/gatk/blog?id=11315) 
2. 











