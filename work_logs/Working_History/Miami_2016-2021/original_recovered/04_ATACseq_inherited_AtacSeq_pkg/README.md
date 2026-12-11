# Instruction for setting and using AtacSeq pipeline

## Install some required tools
```{}
# install the following software

# Anaconda3
# Download Anaconda 4.4.0 For Linux for Python 3.6 version from https://www.anaconda.com/download/
# After downkloading, run the following:
bash Anaconda3-4.4.0-Linux-x86_64.sh

# To use Python3.6 you installed locally, you need to unload default python/2.7.3 firstly
module unload python/2.7.3

# Other required software
conda install -c bioconda cutadapt
conda install -c bioconda sambamba
conda install -c conda-forge -c bioconda samtools bzip2
conda install -c bioconda picard
conda install -c bioconda idr
#pip install --upgrade --force-reinstall numpy
conda install -c conda-forge numpy

# To install pysam in your current conda environment, type:

# add channels
conda config --add channels r
conda config --add channels bioconda
conda config --add channels conda-forge

# list available channels
# less ~/.condarc

conda install pysam

```

## Test environment
```{r} 
module rm python/2.7.3
conda install -c conda-forge -c bioconda samtools bzip2
conda install htslib
```

* To install
```{r}
R -e 'library(devtools);install_github("aiminy/AtacSeq")'
```

* To install genome data for a specific genome(hg19) 
```{r}
R -e 'library(DoGs);library(AtacSeq);AtacSeq:::submitJob("hg19","/scratch/projects/bbc/aiminy_project/AtacSeq")'

```

## To check if atac is installed
```{r}
#change to /nethome/axy148/atac_dnase_pipelines directory, and check
bds atac.bds
```

* To test
```{r}
# On cluster
R -e 'library(DoGs);library(AtacSeq);AtacSeq:::submitJob4testAtacSeq0()'

#On local linux machine
R -e 'library(DoGs);library(AtacSeq);AtacSeq:::testAtacSeqNonCluster("/media/aiminyan/DATA/AtacSeq_Input","/media/aiminyan/DATA/AtacSeq_Output")'

# On Macs
R -e 'sample.info = "~/pegasus/Project/Alejandro_AtacSeq/ATACSeq_sample_mapping.csv";title = "IL-2vsPBS";species = "mm10";input.fq.dir ="~/pegasus/Project/Alejandro_atac/DATA/Formatted";output = "~/pegasus/Project/Alejandro_AtacSeq";library(DoGs);library(AtacSeq);AtacSeq:::testAtacSeqNonCluster2(sample.info,input.fq.dir,title,species,output)'
```

## On linux to run
```{r}
# install mm10 genome data
R -e 'library(DoGs);library(AtacSeq);AtacSeq:::installAtacSeq("mm10","/media/pegasus/Project/Alejandro_AtacSeq")'

# run for  IL2-at-16
R -e 'sample.info = "/media/pegasus/Project/Alejandro_AtacSeq/ATACSeq_sample_mapping.csv";title = "IL-2vsPBS";species = "mm10";input.fq.dir ="/media/pegasus/Project/Alejandro_atac/DATA/Formatted";output = "/media/pegasus/Project/Alejandro_AtacSeq";library(DoGs);library(AtacSeq);AtacSeq:::testAtacSeqNonCluster2(sample.info,input.fq.dir,title,species,output)'

# On linux to run other samples
R -e 'sample.info = "/media//pegasus/Project/Alejandro_AtacSeq/ATACSeq_sample_mapping.csv";species = "mm10";input.fq.dir ="/media/pegasus/Project/Alejandro_atac/DATA/Formatted";output = "/media/pegasus/Project/Alejandro_AtacSeq";AtacSeq:::testAtacSeqNonCluster3(sample.info,input.fq.dir,species,output)'
```
## Upload results from pegausus to dropbox
```bash
git clone https://github.com/andreafabrizi/Dropbox-Uploader.git
chmod +x Dropbox-Uploader/dropbox_uploader.sh
Dropbox-Uploader/dropbox_uploader.sh upload /media/pegasus/Project/Alejandro_AtacSeq Alejandro_AtacSeq_uploaded_2
```

## Make a count table
```{r}
cmd <- "ls -lrth ~/Dropbox/Alejandro_AtacSeq_out_5/*rep? | awk '{print $9}'"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_5"
library(AtacSeq)
AtacSeq:::makeCountTable3(cmd,output.dir)
```

## Differential count analysis

```{r}

input.atac.dir <- "/Users/axy148/.CMVolumes/AiminDropbox/Alejandro_AtacSeq_uploaded_2"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_5"
ppr.merged.bed.file <- "/Users/axy148/Dropbox/Alejandro_AtacSeq_out/FP_PBS_at_0.75.bed"
getCount3(input.atac.dir,ppr.merged.bed.file,output.dir)

input.count.file <- "~/Dropbox/Alejandro_AtacSeq_out_5/count.txt"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_5/DE_4_Overlapping_Peaks"
res <- AtacSeq:::get.DE.pvalue.4.pair.comparision(input.count.file,output.dir)

peakFile <- "/Users/axy148/Dropbox/Alejandro_AtacSeq_out/FP_PBS_at_0.75.bed"
out.dir.name <- "~/Dropbox/Alejandro_AtacSeq_out_5/DE_4_Overlapping_Peaks"
AtacSeq:::makeHeatMap2(peakFile,res,out.dir.name,0.05,0.58)

```

## Generate heatmap
```{r}
ppr.merged.bed.dir <- "~/Dropbox/Alejandro_AtacSeq_out"
out.dir.name <- "~/Dropbox/Alejandro_AtacSeq_out_3"
AtacSeq:::makeHeatMap(ppr.merged.bed.dir,res,out.dir.name,0.05,0.58)

```

## Differential count analysis for unique peaks
```{r}

input.atac.dir <- "/Users/axy148/.CMVolumes/AiminDropbox/Alejandro_AtacSeq_uploaded_2"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_uniq"
ppr.merged.bed.file <- "/Users/axy148/Dropbox/Alejandro_AtacSeq_out_5/FP_PBS_un_0.75.bed"
getCount3(input.atac.dir,ppr.merged.bed.file,output.dir)

cmd <- "ls -lrth ~/Dropbox/Alejandro_AtacSeq_out_uniq/*rep? | awk '{print $9}'"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_uniq"
library(AtacSeq)
AtacSeq:::makeCountTable3(cmd,output.dir)

input.count.file <- "~/Dropbox/Alejandro_AtacSeq_out_uniq/count.txt"
output.dir <- "~/Dropbox/Alejandro_AtacSeq_out_uniq"
res <- AtacSeq:::get.DE.pvalue.4.pair.comparision(input.count.file,output.dir)

peakFile <- "/Users/axy148/Dropbox/Alejandro_AtacSeq_out_5/FP_PBS_un_0.75.bed"
out.dir.name <- "~/Dropbox/Alejandro_AtacSeq_out_uniq"
AtacSeq:::makeHeatMap2(peakFile,res,out.dir.name,0.05,0.58)

```

## Differential count analysis for all peaks
```{r}

input.atac.dir <- "/Users/axy148/.CMVolumes/AiminDropbox/Alejandro_AtacSeq_uploaded_2"

#outputDir <- "~/Dropbox/Alejandro_AtacSeq_out_All_Peaks_2"

#outputDir <- "/Volumes/Aimin4TB/Aimin_Project"

outputDir <- "/Volumes/Bioinformatics/Aimin_project/ATAC-Seq"

ppr.merged.bed.dir <- "/Users/axy148/Dropbox/Alejandro_AtacSeq_out_All_Peaks"

AtacSeq:::AnalysisDEall(input.atac.dir,ppr.merged.bed.dir,outputDir)

```

## Make heatMap  
```{r}

peakFile <-  "~/Dropbox/Alejandro_AtacSeq_out_All_Peaks/FP_PBS_al_0.75.bed"
out.dir.name <- "~/Dropbox/Alejandro_AtacSeq_out_3"
AtacSeq:::makeHeatMap2(peakFile,res,out.dir.name,0.05,0.58)

```

## Get annotation

```r

dir.name="/Users/axy148/Dropbox/Alejandro_AtacSeq_out_All_Peaks"
input.file.pattern="*.bed"
out.dir.name="/Volumes/Bioinformatics/Aimin_project/ATAC-Seq"
txdb="mm10"
DD=5000
anno.res <- AtacSeq:::AnntationUsingChipSeeker(dir.name,input.file.pattern,out.dir.name,txdb=txdb,DD,distanceToTSS_cutoff=5000)

``` 







