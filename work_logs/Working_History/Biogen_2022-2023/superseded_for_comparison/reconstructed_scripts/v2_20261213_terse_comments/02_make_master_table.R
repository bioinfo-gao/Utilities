#!/usr/bin/env Rscript
# Merge rMATS + LeafCutter + MAJIQ(v1) results of ONE comparison into a single long "master table",
# then write the pre-filtered event table used by the downstream DSG scripts.
# Reconstructed from sub.make_master_table_v2.R / _ZG.R / _ZG_03_29.R (2022-02..03) -- logic kept, paths/debug removed.
# Filter defaults follow the file names used downstream: dPSI0.1_padj0.05_M50_EdPSI0.1_PdPSI0.9
suppressPackageStartupMessages({library(tidyverse); library(data.table); library(glue)})
parse_cli <- function(defaults) {   # minimal --key value / --key=value parser (no optparse dependency)
  a <- commandArgs(TRUE); o <- defaults; i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i]); v <- NA
    if (grepl("=", k)) { v <- sub("^[^=]*=", "", k); k <- sub("=.*$", "", k) } else { v <- a[i + 1]; i <- i + 1 }
    if (!k %in% names(defaults)) stop("unknown option --", k)
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v; i <- i + 1
  }
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}
opt <- parse_cli(list(in_dir = NA_character_,          # contains rmats/ leafcutter/ majiq_v1/ (any subset)
                      out_dir = "", out_prefix = NA_character_, majiq_cutoffs = "0.1 0.2 0.3 0.4",
                      min_dpsi = 0.1, max_fdr = 0.05,
                      min_M = 50,                       # rMATS: max of the mean IJC/SJC per group
                      min_pdpsi = 0.9))
if (!nzchar(opt$out_dir)) opt$out_dir <- opt$in_dir
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)
cuts <- unlist(strsplit(opt$majiq_cutoffs, "[ ,;]+"))
mean_csv <- function(x) vapply(strsplit(as.character(x), ","), function(v) mean(as.numeric(v), na.rm = TRUE), 0)
collapse_info <- function(df, key) {          # all non-key columns -> "col:value|col:value"
  df[] <- Map(function(n, v) paste0(n, ":", v), names(df), df)
  df[[key]] <- type.convert(sub(paste0("^", key, ":"), "", df[[key]]), as.is = TRUE)  # back to the key's original type for joining
  tidyr::unite(df, "Event_info", -all_of(key), sep = "|")
}
parts <- list()

## ---- rMATS (JCEC = junction + exon-body counts)
rm_dir <- file.path(opt$in_dir, "rmats")
if (dir.exists(rm_dir)) {
  ev <- c("A3SS", "A5SS", "MXE", "RI", "SE")
  parts$rmats <- rbindlist(lapply(ev, function(e) {
    f <- as.data.frame(fread(file.path(rm_dir, glue("{e}.MATS.JCEC.txt"))))
    names(f) <- make.unique(names(f))
    f <- f %>% mutate(Event = e, Algorithm = "rmats",
                      M = pmax(mean_csv(IJC_SAMPLE_1), mean_csv(IJC_SAMPLE_2), mean_csv(SJC_SAMPLE_1), mean_csv(SJC_SAMPLE_2)),
                      PSI_1 = mean_csv(IncLevel1), PSI_2 = mean_csv(IncLevel2)) %>%
      rename(dPSI = IncLevelDifference)
    keep <- c("chr", "strand", "geneSymbol", "GeneID", "Event", "Algorithm", "FDR", "PValue", "dPSI", "M", "PSI_1", "PSI_2")
    info <- collapse_info(f %>% select(-any_of(c(keep, "ID.1"))), "ID")
    f %>% left_join(info, by = "ID") %>% select(all_of(keep), Event_info)
  }))
  # NB rMATS dPSI = PSI(b1) - PSI(b2); with b1 = reference this is ref - alt. Check sign before interpreting direction.
}

## ---- LeafCutter
lc_dir <- file.path(opt$in_dir, "leafcutter")
if (dir.exists(lc_dir)) {
  cs <- fread(file.path(lc_dir, "leafcutter_ds_res_cluster_significance.txt"))
  message("LeafCutter clusters not 'Success': ", sum(cs$status != "Success"))
  cs <- drop_na(cs)
  es <- fread(file.path(lc_dir, "leafcutter_ds_res_effect_sizes.txt"))
  es$cluster <- paste0(str_split_fixed(es$intron, ":", 5)[, 1], ":", str_split_fixed(es$intron, ":", 5)[, 4])
  load(file.path(lc_dir, "leafviz.Rdata"))       # provides `clusters` (gene annotation per cluster)
  an <- clusters %>% mutate(cluster = paste0(str_split_fixed(coord, ":", 2)[, 1], ":", clusterID),
                            gene = gsub("</?i>", "", gene)) %>% select(-clusterID, -FDR)
  lc <- es %>% full_join(cs, by = "cluster") %>% full_join(an, by = "cluster") %>%
    transmute(intron, geneSymbol = gene, Event = cluster, FDR = p.adjust, PValue = p, dPSI = deltapsi,
              M = status, PSI_1 = alternative, PSI_2 = reference, Annotation_leafcutter = annotation,
              chr = str_split_fixed(coord, ":", 2)[, 1], strand = str_split_fixed(intron, ":", 5)[, 5],
              Algorithm = "leafcutter") %>% filter(FDR < 1)
  parts$leafcutter <- lc %>% mutate(Event_info = paste0("intron:", intron)) %>% select(-intron)
}

## ---- MAJIQ v1 (one voila tsv per dPSI cutoff; per-junction values are ';'-collapsed)
mj_dir <- file.path(opt$in_dir, "majiq_v1")
if (dir.exists(mj_dir)) {
  parts$majiq <- rbindlist(setNames(lapply(cuts, function(ct) {
    m <- fread(file.path(mj_dir, glue("cutoff_{ct}_reference_alternative.deltapsi.tsv")))
    m <- m %>% rename(geneSymbol = `#Gene Name`, GeneID = `Gene ID`, Event = `LSV ID`) %>%
      mutate(Algorithm = "majiq",
             Event_type = case_when(A5SS & !A3SS & !ES ~ "A5SS", A3SS & !A5SS & !ES ~ "A3SS", ES & !A3SS & !A5SS ~ "ES",
                                    A5SS & A3SS & !ES ~ "A5SS_A3SS", A5SS & ES & !A3SS ~ "A5SS_ES", A3SS & ES & !A5SS ~ "A3SS_ES",
                                    A3SS & A5SS & ES ~ "A5SS_A3SS_ES", TRUE ~ "MXE/RI"))
    ex <- m %>% select(Event, dPSI = `E(dPSI) per LSV junction`, PSI_1 = `alternative E(PSI)`, PSI_2 = `reference E(PSI)`,
                       Junc_coords = `Junctions coords`, PdPSI = matches("^P\\(.*>")) %>%
      separate_rows(dPSI, PSI_1, PSI_2, Junc_coords, PdPSI, sep = ";") %>%
      mutate(across(c(dPSI, PSI_1, PSI_2, PdPSI), as.numeric))
    info <- collapse_info(m %>% select(Event, `LSV Type`, `Exons coords`, `IR coords`), "Event")
    m %>% select(chr, strand, geneSymbol, GeneID, Event, Event_type, Algorithm) %>% full_join(ex, by = "Event") %>% left_join(info, by = "Event")
  }), cuts), idcol = "Cutoff_dPSI", fill = TRUE)
  parts$majiq$Cutoff_dPSI <- as.numeric(parts$majiq$Cutoff_dPSI)
}

stopifnot(length(parts) > 0)
master <- rbindlist(parts, fill = TRUE)
fwrite(master, file.path(opt$out_dir, glue("{opt$out_prefix}_master_table.csv")))
message(glue("master table: {nrow(master)} rows; by algorithm: "), paste(capture.output(print(table(master$Algorithm))), collapse = " "))

## ---- pre-filter (one row per event that passes its algorithm's own evidence rule)
flt <- master %>% filter(
  (Algorithm == "rmats"      & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr & suppressWarnings(as.numeric(M)) >= opt$min_M) |
  (Algorithm == "leafcutter" & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr) |
  (Algorithm == "majiq"      & abs(dPSI) >= opt$min_dpsi & PdPSI >= opt$min_pdpsi))
tag <- glue("dPSI{opt$min_dpsi}_padj{opt$max_fdr}_M{opt$min_M}_EdPSI{opt$min_dpsi}_PdPSI{opt$min_pdpsi}")
fwrite(flt, file.path(opt$out_dir, glue("filteredevents_{opt$out_prefix}_{tag}.csv")))
# filter-impact audit: rows before/after per algorithm
audit <- full_join(count(master, Algorithm, name = "rows_before"), count(flt, Algorithm, name = "rows_after"), by = "Algorithm")
fwrite(audit, file.path(opt$out_dir, glue("filter_audit_{opt$out_prefix}.tsv")), sep = "\t"); print(audit)
