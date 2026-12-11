require(MotifDb)
require(universalmotif)
# BiocManager::install("universalmotif")
motif.mm = query(MotifDb,"Mmusculus")
foxp3.mat = query(MotifDb, 'Foxp3')
foxp3.mat_converted = convert_motifs(foxp3.mat)
write_homer(foxp3.mat_converted[2], "~/Desktop/Projects/Alejandro/Foxp3_H10MO.motif", logodds_threshold = 0.6, overwrite = FALSE,
            append = FALSE)