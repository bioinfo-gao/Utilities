# for data submission
analysis_path = "/Users/yxb173/Dropbox (BBSR)/james_backup/Ubuntu/Projects/Steven_rnaseq/"

# read metadata
meta_tab = readxl::read_excel(file.path(analysis_path, "TNBC_SRA_metadata.xlsx"), sheet = 2)

#
meta_tab$filename = paste0(meta_tab$"sample_name", "_1.fq.gz")
meta_tab$filename2 = paste0(meta_tab$"sample_name", "_2.fq.gz")

#
write.table(meta_tab, file.path(analysis_path, "meta_tab.xls"), sep="\t",quote=F,row.names = F)

#command line upload files

#mkdir TNBC_srafiles

#find /data/James/Steven/RNAseq/Clean/ -name "*.fq.gz" -exec ln -s {} . \;

## get the key file from webpage submission step 6
#ascp -i /data/James/Steven/aspera.openssh.txt -QT -l100m -k1 -d /data/James/Steven/TNBC_srafiles subasp@upload.ncbi.nlm.nih.gov:uploads/yban_med.miami.edu_2bo1XYDe