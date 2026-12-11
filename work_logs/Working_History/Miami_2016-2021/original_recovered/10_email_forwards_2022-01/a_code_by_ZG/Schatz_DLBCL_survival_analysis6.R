## event eg. swith 0 1 in $Censored

########## (1) bash for featire count ####################################
# # 1. # commanlind code to count reads from bam files, please try a few files first!
# https://www.jianshu.com/p/49d035b121b8
#  -g <string>         Specify attribute type in GTF annotation. 'gene_id' by default

# conda activate
# conda install subread # for featureCounts
# Ncores=64 

# for bam_file in /data/ZG/RNA-seq/Schatz-RNAseq/*bam               #  around 2 hours # ====== run with 14 core in fact
# do
# sample_name=$(basename $bam_file )
# out_count_file=${sample_name%%.*}.count  # delecte
# featureCounts -T $Ncores -s 1 -p -g gene_id -a /data/Genome_Ref/Homo_sapiens/UCSC/hg19/Annotation/Genes/genes.gtf -o $out_count_file $bam_file
# done
######## =======bash above ======= ####################################


############ (2) =========== prepare pateint sample information
# guess_encoding("/data/ZG/RNA-seq/Schatz-count/DLBCL Prognostic Data_Cell 2017_Dave Lab-panel-2.tsv")     #### readr for the follwing  "fileEncoding"
Schatz.Stype = read.table("/data/ZG/RNA-seq/Schatz-count/DLBCL Prognostic Data_Cell 2017_Dave Lab-panel-2.tsv", header=T, sep = "\t", fill = T, fileEncoding= "UTF-16")               ####
dim(Schatz.Stype)
head(Schatz.Stype)
head(Schatz.Stype[,1:35])
colnames(Schatz.Stype)
table(Schatz.Stype$Censored)

Schatz.Stype2 <- Schatz.Stype[,c("Sample..ID", "Overall.Survival.years", "Censored", "Genomic.Risk.Model")]
Schatz.Stype2$event = 1- Schatz.Stype2$Censored    ####  swith 0 and 1 for event 
Schatz.Stype2$Sample..ID <- as.integer(Schatz.Stype2$Sample..ID)
colnames(Schatz.Stype2)[colnames(Schatz.Stype2)=="Sample..ID"] <- "ID"
dim(Schatz.Stype2)
head(Schatz.Stype2)
table(Schatz.Stype2$Genomic.Risk.Model)
dim(Schatz.Stype2)                          ## contain extra patients information 1001, 775 have bam files


############ (3) =========== merge the gene count for each sample
require(simPH)
library("survival")

count_dir="/data/ZG/RNA-seq/Schatz-count/count"
count_files = list.files(path = count_dir, pattern = ".count")
count_files

rawdata.Schatz = data.frame()

for (i in 1:length(count_files)) { #for (i in 1:10) {    #i=1
    print(i)
    rawdata.Schatz_tmp = read.table(file.path(count_dir, count_files[i]), header = T, check.names = F)
    dim(rawdata.Schatz_tmp)
    samples_base_name  <- basename(colnames(rawdata.Schatz_tmp)[7])
    samples_short_name <- unlist(strsplit(samples_base_name, split="\\."))[[1]] # split is regex
    
    rawdata.Schatz_working <- rawdata.Schatz_tmp[,c(1, 7)]
    #head(rawdata.Schatz_working)
    colnames(rawdata.Schatz_working) <- c("Geneid", samples_short_name)
    #head(rawdata.Schatz_working)
    if (i == 1) {
        rawdata.Schatz = rawdata.Schatz_working
    }
    rawdata.Schatz = merge(rawdata.Schatz,   rawdata.Schatz_working, all=TRUE)
    head(rawdata.Schatz)
    dim(rawdata.Schatz)
}

dim(rawdata.Schatz)
tail(rawdata.Schatz[,1:3])
rawdata.Schatz[1:10,1:3]

row.names(rawdata.Schatz) <- rawdata.Schatz$Geneid
rawdata.Schatz$Geneid <- NULL

rawdata.Schatz.mx <- as.matrix(rawdata.Schatz)

dim(rawdata.Schatz.mx)
colnames(rawdata.Schatz.mx)
head(rawdata.Schatz.mx[1:2, 1:2])


############ (4) =========== normalized the counts for differential analysis 
rawdata.Schatz_colnames <- as.factor(colnames(rawdata.Schatz))
rawdata.Schatz_colnames <- as.data.frame(rawdata.Schatz_colnames)
head(rawdata.Schatz_colnames)
dim(rawdata.Schatz_colnames)
rawdata.Schatz_colnames$ID <- sapply(strsplit(as.character(rawdata.Schatz_colnames$rawdata.Schatz_colnames), split = "_"), "[", 2) # https://stackoverflow.com/questions/41336606/accessing-element-of-a-split-string-in-r
rawdata.Schatz_colnames$ID <- as.integer(rawdata.Schatz_colnames$ID)  

head(Schatz.Stype2)
head(rawdata.Schatz_colnames)

matched_Mtx = dplyr::left_join(rawdata.Schatz_colnames, Schatz.Stype2, by = "ID", sort = T )         # added 12-18-2018 merge may have order changes  #from dplyr
head(matched_Mtx)
dim(matched_Mtx)
tail(matched_Mtx, 100)
matched_Mtx

colnames(rawdata.Schatz) <- matched_Mtx$ID                               
dim(rawdata.Schatz)
rawdata.Schatz[1:3, 1:3]


rawdata.Schatz.matrix <- as.matrix(rawdata.Schatz)
samples <- colnames(rawdata.Schatz.matrix)
samples
head(samples)
length(unique(samples)) == length(samples)    # make sure no repeated name

group           <- data.frame( ID)           # group is needed for DESeqDataSetFromMatrix
identical(as.character(group$ID), colnames(rawdata.Schatz.matrix))   # this step is critical

dds_data <- DESeqDataSetFromMatrix(countData = rawdata.Schatz.matrix,
                                   colData = group,       #
                                   design = ~ 1)          #

dds              <- estimateSizeFactors(dds_data)
factorized_reads <- counts(dds, normalized = TRUE)
factorized_reads <- as.data.frame(factorized_reads)
dim(factorized_reads)
factorized_reads[1:10, 1:5]

# Out_dir <- "/data/ZG/RNA-seq/Schatz-count/output"                        
# write.csv(rawdata.Schatz, file.path(Out_dir, "rawdata.Schatz.csv"), row.names=T)    
# write.csv(factorized_reads, file.path(Out_dir, "factorized_norm_reads.csv"), row.names=T)

############ (5) =========== calculate the survival association and generate plots, for  two genes TFRC and GAK.
plot_out_dir="/data/ZG/RNA-seq/Schatz-code/plots"
express_data = factorized_reads

surv_gene_expr = function(data_info, data_expr, row.index, strata = NULL, 
                          tt = "", xlab = "Month", coln_time = "_TIME_TO_EVENT", coln_event="event",
                          return_sum_plot = T, gene_label = "Expression", legend_lab = ""){
    
    # data_expr=factorized_reads
    #data_info=matched_Mtx
    slected_patient_ID <- data_info$ID
    head(data_info)
    
    data_expr[1:3, 1:3]
    dim(data_expr)
    data_expr <-  data_expr[,which(colnames(data_expr) %in% slected_patient_ID)]
    
    expr_g =  data.frame(t(data_expr[row.index,])) 
    expr_g$Highlow = ifelse(expr_g[,1] >= median(expr_g[,1]), "High", "Low")  # just keep the "1" as only 1 colomn, and select  this column
    head(expr_g)
    dim(expr_g)
    
    data_info = merge(data_info, expr_g, by.x = "ID", by.y = "row.names", sort=F)
    head(data_info)
    
    if(!is.null(strata)){
        data_info$Highlow_strata = paste0(gene_label, "(",data_info$Highlow, ") ", strata,"(", data_info[, strata],")")
        data_info$Variable = as.character(data_info$Highlow_strata)
        data_info$strata = factor(data_info[, strata])
    }else{
        data_info$Variable = as.character(data_info$Highlow)
    }
    
    data_info$`_TIME_TO_EVENT` = as.numeric(data_info[,coln_time])
    data_info$event            = as.numeric(data_info[,coln_event])
    
    #log-rank test for high vs low
    if(!is.null(strata)){
        coxfit1 = coxph(Surv(`_TIME_TO_EVENT`, event) ~ strata, data = data_info)
        TEMP.test.cox = coxph(Surv(`_TIME_TO_EVENT`, event) ~ Highlow + strata, data = data_info)
        coxph.result = summary(TEMP.test.cox)
        p.TEMP.test = format(coxph.result$coefficients[1, "Pr(>|z|)"], digits = 2)
        print(coxph.result)
        print(anova(coxfit1, TEMP.test.cox))

    }else{
        TEMP.test.cox = coxph(Surv(`_TIME_TO_EVENT`, event) ~ Variable, data = data_info)
        coxph.result = summary(TEMP.test.cox)
        p.TEMP.test = format(coxph.result$sctest[3], digits = 2)
        # print(coxph.result)
    }
    
    if(return_sum_plot){
        
        gene_symbol <- colnames(data_info)[7]   ####################### this one need check every time
        pdf(file=paste0(plot_out_dir,"/",gene_symbol,"_for_overall_survival.pdf"), width=8, height=10)
        grp_name = names(table(data_info$Variable))
        col_grp = c("red", "black")[1:length(grp_name)]
        plot(survfit(Surv(`_TIME_TO_EVENT`, event) ~ Variable, data = data_info), #
             col=col_grp, lty=c(1,1), ylab = "Survival probability", xlab = xlab, bty="L", lwd = 2, main=paste0( gene_symbol ," with " , tt) ) ## changed title ZG
        legend(x="bottomleft", grp_name, lty=c(1,1), lwd =2, col=col_grp, bty = "n", 
               title = legend_lab)
        
        if(!is.null(strata)){
        #    mtext(paste0("( ", gene_symbol, " : High expression vs Low repression, p=", p.TEMP.test, ", n=", nrow(data_info), ")"))
        }else{
           
             mtext( paste0("( ", gene_symbol, " : High expression vs Low repression",", n=", nrow(data_info), ")" ) )
             message <- paste0("The coef : ", round(coxph.result$coefficients[1], 2), "  the Pvalue : ", p.TEMP.test) 
             mtext( message , side=3, line=-1.5, at=6, cex=1.0)  # at change the messege to near central
        }
        #print(coxph.result)  
        print(coxph.result$coefficients)  
        dev.off()
    }else{
        coxph.result
    }
}

# pdf(file=paste0(Out_dir,"/",gene.list[1],"_RFS_NKI-295.pdf"), width=4, height=4)


clin_inf             = matched_Mtx 
clin_inf_high_risk   = matched_Mtx[which(matched_Mtx$Genomic.Risk.Model == "High risk"), ] 
clin_inf_medium_risk = matched_Mtx[which(matched_Mtx$Genomic.Risk.Model == "Medium risk"), ] 
clin_inf_low_risk    = matched_Mtx[which(matched_Mtx$Genomic.Risk.Model == "Low risk"), ] 


head(clin_inf)  
head(clin_inf_high_risk )  
head(clin_inf_medium_risk )
head(clin_inf_low_risk  )  
dim(clin_inf) 
dim(clin_inf_high_risk ) 
dim(clin_inf_medium_risk )
dim(clin_inf_low_risk  )  

factorized_reads[1:3,1:3]
dim(factorized_reads)

which(row.names(factorized_reads) == "TFRC") # 23358 (Transferrin Receptor 1) and GAK (Cyclin G-associated kinase)
which(row.names(factorized_reads) == "GAK")  # 7048

# (1) data_infr, select one of "total_patients", "high-risk-patients", "medium-rist patients" and "low risk patients"
# (2), gene select 7048 for GAK or 23358 for TFRC

surv_gene_expr(
    #data_info=clin_inf ,                #  ===== patients ====== 1st of the 4 options 
    data_info=clin_inf_high_risk,        #  ===== patients ====== 2nd of the 4 options 
    #data_info=clin_inf_medium_risk,     #  ===== patients ====== 3rd of the 4 options 
    #data_info=clin_inf_low_risk,        #  ===== patients ====== 4th of the 4 options 
    data_expr=factorized_reads,                   
    #row.index= 7048,                    #  ===== gene ====== 1st of the 2 options 
    row.index= 23358,                    #  ===== gene ====== 2nd of the 2 options 
    strata = NULL,
    tt = "Overall survival",        #
    xlab = "Year",                  #
    coln_time = "Overall.Survival.years",   #
    coln_event="event",             # event means death
    return_sum_plot = T, 
    gene_label = "Expression", 
    legend_lab = "")
