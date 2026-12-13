# 在 10T 盘创建引用库 # ===> Shift enter to run the lines 
mkdir -p /Work_bio/references/human_gencode_v45
cd /Work_bio/references/human_gencode_v45

# 下载 GENCODE v45 (GRCh38)
# 基因组序列 (Primary assembly 建议) # this is 
wget https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_45/GRCh38.primary_assembly.genome.fa.gz
# 注释文件 (Comprehensive set)
wget https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_45/gencode.v45.annotation.gtf.gz

# 解压（部分流程需要解压后的文件）
gunzip *.gz

###### download from SharePoint (if needed) ######
pip install onedrive-downloader