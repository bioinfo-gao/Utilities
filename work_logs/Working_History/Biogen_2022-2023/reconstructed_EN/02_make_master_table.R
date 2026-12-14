#!/usr/bin/env Rscript
# =============================================================================
# 02_make_master_table.R  --  merge the results of three splicing tools into one table, then pre-filter
# =============================================================================
#
# [Goal]
#   After rMATS / LeafCutter / MAJIQ finish for one comparison (treatment vs control), their output formats
#   are completely different. This script unifies column names and stacks them into a "master table".
#
# [Position in the workflow]
#   01_run_splicing_3tools.sh   runs the three tools, one directory per comparison
#            ↓
#   02  this script             run once per comparison
#            ↓
#   filteredevents_*.csv  →  03_dsg_gene_summary.R        (summarize comparisons at gene level)
#   *_master_table.csv    →  08_on_target_eoi_vs_dsg.R    (check the HTT on-target exon)
#
# [Input] three subdirectories under --in_dir; a missing one is skipped
#   rmats/       {A3SS,A5SS,MXE,RI,SE}.MATS.JCEC.txt
#   leafcutter/  cluster_significance.txt, effect_sizes.txt, leafviz.Rdata
#   majiq_v1/    cutoff_<c>_reference_alternative.deltapsi.tsv (one per cutoff)
#
# [Output] written to --out_dir
#   <prefix>_master_table.csv          all events, unfiltered
#   filteredevents_<prefix>_<thresholds>.csv  rows passing the pre-filter
#   filter_audit_<prefix>.tsv          rows per tool before and after filtering
#
# [Steps]
#   Step 0  load packages, read command-line arguments
#   Step 1  two small helper functions
#   Step 2  read rMATS
#   Step 3  read LeafCutter
#   Step 4  read MAJIQ
#   Step 5  stack the three, write master table
#   Step 6  pre-filter by each tool's own evidence criteria; write filtered results and audit table
#
# [Read before using results: two columns mean different things across tools]
#   PSI_1 / PSI_2   rMATS: PSI_1 = reference,   PSI_2 = alternative
#                   LeafCutter, MAJIQ: PSI_1 = alternative, PSI_2 = reference
#                   (as in the 2022 original script; kept unchanged here)
#   Sign of dPSI       rMATS is reference - alternative;
#                   use only abs(dPSI) across tools; confirm the direction tool by tool first
#
# [Usage]
#   Rscript 02_make_master_table.R --in_dir out/CMP_vs_DMSO \
#           --out_dir filt --out_prefix CMP_vs_DMSO
#
# [Source] rebuilt from sub.make_master_table_v2.R / _ZG.R / _ZG_03_29.R (2022-02 to 03).
#          Original logic kept, local paths and debug code removed; the filter audit table is new in this rebuild.
# =============================================================================


# Step 0 · Load packages, read command-line arguments --------------------------

suppressPackageStartupMessages({
  library(tidyverse)    # dplyr / tidyr / stringr / purrr: table wrangling
  library(data.table)   # fread / fwrite / rbindlist: large file I/O and binding
  library(glue)         # "{variable}" string interpolation
})

# Parse --key value or --key=value without optparse.
#   defaults  argument names and defaults; a default of NA means required
#   returns    a list of the same structure; inputs for numeric defaults are converted to numeric
parse_cli <- function(defaults) {
  a <- commandArgs(TRUE)
  o <- defaults
  i <- 1
  while (i <= length(a)) {
    k <- sub("^--", "", a[i])
    v <- NA
    if (grepl("=", k)) {                      # --key=value form
      v <- sub("^[^=]*=", "", k)
      k <- sub("=.*$", "", k)
    } else {                                  # --key value form, consumes one extra word
      v <- a[i + 1]
      i <- i + 1
    }
    if (!k %in% names(defaults)) stop("unknown option --", k)   # Misspelled argument names raise an error
    o[[k]] <- if (is.numeric(defaults[[k]])) as.numeric(v) else v
    i <- i + 1
  }
  # Whatever is still NA is a missing required argument
  miss <- names(o)[vapply(o, function(x) length(x) == 1 && is.na(x), TRUE)]
  if (length(miss)) stop("missing required option(s): ", paste0("--", miss, collapse = " "))
  o
}

opt <- parse_cli(list(
  in_dir        = NA_character_,       # Required: directory containing rmats/ leafcutter/ majiq_v1/
  out_dir       = "",                  # If omitted, write back to in_dir
  out_prefix    = NA_character_,       # Required: comparison name, used in output file names
  majiq_cutoffs = "0.1 0.2 0.3 0.4",   # MAJIQ dPSI cutoffs to read
  min_dpsi      = 0.1,                 # Filter: |dPSI| lower bound shared by all three tools
  max_fdr       = 0.05,                # Filter: FDR upper bound for rMATS and LeafCutter
  min_M         = 50,                  # Filter: rMATS minimum supporting reads
  min_pdpsi     = 0.9                  # Filter: MAJIQ minimum P(dPSI)
))

if (!nzchar(opt$out_dir)) opt$out_dir <- opt$in_dir
dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)

cuts <- unlist(strsplit(opt$majiq_cutoffs, "[ ,;]+"))   # "0.1 0.2" -> c("0.1", "0.2")


# Step 1 · Helper functions ----------------------------------------------------

# rMATS writes replicate values in one cell ("12,15,9"); take the mean
mean_csv <- function(x)
  vapply(strsplit(as.character(x), ","), function(v) mean(as.numeric(v), na.rm = TRUE), 0)

# Keep tool-specific columns without creating dozens of sparse columns in the merged table:
# collapse all non-key columns into one Event_info column, format "name:value|name:value"
collapse_info <- function(df, key) {
  df[] <- Map(function(n, v) paste0(n, ":", v), names(df), df)       # Prefix each value with its column name
  # Key columns are needed for joins: strip the prefix and restore the original type
  df[[key]] <- type.convert(sub(paste0("^", key, ":"), "", df[[key]]), as.is = TRUE)
  tidyr::unite(df, "Event_info", -all_of(key), sep = "|")
}

parts <- list()   # Steps 2-4 each add one table; step 5 merges


# Step 2 · rMATS ---------------------------------------------------------------
# One row = one splicing event. One file for each of five event types.
# Use the JCEC version (junction + exon-body reads), not the junction-only JC version.

rm_dir <- file.path(opt$in_dir, "rmats")
if (dir.exists(rm_dir)) {
  ev <- c("A3SS", "A5SS", "MXE", "RI", "SE")   # Alternative 3'/5' site, mutually exclusive exons, intron retention, exon skipping
  parts$rmats <- rbindlist(lapply(ev, function(e) {

    f <- as.data.frame(fread(file.path(rm_dir, glue("{e}.MATS.JCEC.txt"))))
    names(f) <- make.unique(names(f))          # rMATS has two ID columns; rename the duplicate to ID.1

    f <- f %>%
      mutate(
        Event     = e,
        Algorithm = "rmats",
        # M = support strength: largest of the mean inclusion (IJC) / skipping (SJC) reads of both groups
        M         = pmax(mean_csv(IJC_SAMPLE_1), mean_csv(IJC_SAMPLE_2),
                         mean_csv(SJC_SAMPLE_1), mean_csv(SJC_SAMPLE_2)),
        PSI_1     = mean_csv(IncLevel1),       # Group 1 = b1 = reference (see script 01)
        PSI_2     = mean_csv(IncLevel2)        # Group 2 = b2 = alternative
      ) %>%
      rename(dPSI = IncLevelDifference)        # Group 1 - group 2

    # Keep common columns; pack the rest (exon coordinates etc.) into Event_info
    keep <- c("chr", "strand", "geneSymbol", "GeneID", "Event", "Algorithm",
              "FDR", "PValue", "dPSI", "M", "PSI_1", "PSI_2")
    info <- collapse_info(f %>% select(-any_of(c(keep, "ID.1"))), "ID")

    f %>%
      left_join(info, by = "ID") %>%
      select(all_of(keep), Event_info)
  }))
}


# Step 3 · LeafCutter ----------------------------------------------------------
# One row = one intron. Significance is per cluster (introns sharing splice sites),
# dPSI is per intron, so the three tables are joined by cluster ID.

lc_dir <- file.path(opt$in_dir, "leafcutter")
if (dir.exists(lc_dir)) {

  # 3a. Cluster-level significance
  cs <- fread(file.path(lc_dir, "leafcutter_ds_res_cluster_significance.txt"))
  message("LeafCutter clusters not 'Success': ", sum(cs$status != "Success"))
  cs <- drop_na(cs)                            # Clusters that could not be tested have no p value; removed here

  # 3b. Intron-level effect size. intron looks like chr:start:end:clu_N_strand; fields 1 and 4 give the cluster ID
  es <- fread(file.path(lc_dir, "leafcutter_ds_res_effect_sizes.txt"))
  es$cluster <- paste0(str_split_fixed(es$intron, ":", 5)[, 1], ":",
                       str_split_fixed(es$intron, ":", 5)[, 4])

  # 3c. Cluster gene annotation from the leafviz .Rdata (load gives the object `clusters`)
  load(file.path(lc_dir, "leafviz.Rdata"))
  an <- clusters %>%
    mutate(cluster = paste0(str_split_fixed(coord, ":", 2)[, 1], ":", clusterID),
           gene    = gsub("</?i>", "", gene)) %>%   # Gene names carry <i> italic tags; remove them
    select(-clusterID, -FDR)

  # 3d. Merge the three tables, rename to common columns
  lc <- es %>%
    full_join(cs, by = "cluster") %>%
    full_join(an, by = "cluster") %>%
    transmute(
      intron,
      geneSymbol            = gene,
      Event                 = cluster,
      FDR                   = p.adjust,
      PValue                = p,
      dPSI                  = deltapsi,
      M                     = status,          # Note: M here is the test status text, not a read count
      PSI_1                 = alternative,
      PSI_2                 = reference,
      Annotation_leafcutter = annotation,
      chr                   = str_split_fixed(coord, ":", 2)[, 1],
      strand                = str_split_fixed(intron, ":", 5)[, 5],
      Algorithm             = "leafcutter"
    ) %>%
    filter(FDR < 1)                            # Remove rows with FDR = 1 or missing

  parts$leafcutter <- lc %>%
    mutate(Event_info = paste0("intron:", intron)) %>%
    select(-intron)
}


# Step 4 · MAJIQ v1 ------------------------------------------------------------
# Raw output is one row per LSV (local splicing variation),
# with values of several junctions separated by ";" in a row; expand to one row per junction.
# One file per dPSI cutoff; all are read and distinguished by the Cutoff_dPSI column,
# so the same junction appears several times in the result.

mj_dir <- file.path(opt$in_dir, "majiq_v1")
if (dir.exists(mj_dir)) {
  parts$majiq <- rbindlist(setNames(lapply(cuts, function(ct) {

    m <- fread(file.path(mj_dir, glue("cutoff_{ct}_reference_alternative.deltapsi.tsv")))

    # 4a. Rename columns and derive the event type from three boolean columns
    m <- m %>%
      rename(geneSymbol = `#Gene Name`, GeneID = `Gene ID`, Event = `LSV ID`) %>%
      mutate(
        Algorithm  = "majiq",
        Event_type = case_when(                # A5SS / A3SS: alternative 5'/3' site; ES: exon skipping
          A5SS & !A3SS & !ES ~ "A5SS",
          A3SS & !A5SS & !ES ~ "A3SS",
          ES   & !A3SS & !A5SS ~ "ES",
          A5SS & A3SS & !ES  ~ "A5SS_A3SS",
          A5SS & ES   & !A3SS ~ "A5SS_ES",
          A3SS & ES   & !A5SS ~ "A3SS_ES",
          A3SS & A5SS & ES   ~ "A5SS_A3SS_ES",
          TRUE               ~ "MXE/RI"        # None of the three
        )
      )

    # 4b. Expand ";"-separated multi-value columns, one row per junction
    ex <- m %>%
      select(Event,
             dPSI        = `E(dPSI) per LSV junction`,
             PSI_1       = `alternative E(PSI)`,
             PSI_2       = `reference E(PSI)`,
             Junc_coords = `Junctions coords`,
             PdPSI       = matches("^P\\(.*>")) %>%   # P(|dPSI| > cutoff); the column name depends on the cutoff
      separate_rows(dPSI, PSI_1, PSI_2, Junc_coords, PdPSI, sep = ";") %>%
      mutate(across(c(dPSI, PSI_1, PSI_2, PdPSI), as.numeric))

    # 4c. Pack LSV-level information into Event_info and join back to the expanded junction rows
    info <- collapse_info(m %>% select(Event, `LSV Type`, `Exons coords`, `IR coords`), "Event")

    m %>%
      select(chr, strand, geneSymbol, GeneID, Event, Event_type, Algorithm) %>%
      full_join(ex, by = "Event") %>%
      left_join(info, by = "Event")

  }), cuts), idcol = "Cutoff_dPSI", fill = TRUE)

  parts$majiq$Cutoff_dPSI <- as.numeric(parts$majiq$Cutoff_dPSI)
}


# Step 5 · Merge into the master table -----------------------------------------
# fill = TRUE: columns a tool lacks are NA (e.g. only MAJIQ has PdPSI)

stopifnot(length(parts) > 0)                   # None of the three subdirectories was found
master <- rbindlist(parts, fill = TRUE)

fwrite(master, file.path(opt$out_dir, glue("{opt$out_prefix}_master_table.csv")))
message(glue("master table: {nrow(master)} rows; by algorithm: "),
        paste(capture.output(print(table(master$Algorithm))), collapse = " "))


# Step 6 · Pre-filter and audit ------------------------------------------------
# The three tools use different statistics, so each has its own criteria:
#   rMATS       |dPSI| >= 0.1, FDR < 0.05, M >= 50
#   LeafCutter  |dPSI| >= 0.1, FDR < 0.05
#   MAJIQ       |dPSI| >= 0.1, P(dPSI) >= 0.9
# A stricter |dPSI| threshold is added in script 03.

flt <- master %>% filter(
  # Column M holds LeafCutter status text, so it is character; convert to numeric before comparing
  (Algorithm == "rmats"      & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr &
                               suppressWarnings(as.numeric(M)) >= opt$min_M) |
  (Algorithm == "leafcutter" & abs(dPSI) >= opt$min_dpsi & FDR < opt$max_fdr) |
  (Algorithm == "majiq"      & abs(dPSI) >= opt$min_dpsi & PdPSI >= opt$min_pdpsi))

# Thresholds go into the file name; script 03 finds files by this naming rule
tag <- glue("dPSI{opt$min_dpsi}_padj{opt$max_fdr}_M{opt$min_M}_EdPSI{opt$min_dpsi}_PdPSI{opt$min_pdpsi}")
fwrite(flt, file.path(opt$out_dir, glue("filteredevents_{opt$out_prefix}_{tag}.csv")))

# Audit table: rows per tool before and after filtering
audit <- full_join(count(master, Algorithm, name = "rows_before"),
                   count(flt,    Algorithm, name = "rows_after"),
                   by = "Algorithm")
fwrite(audit, file.path(opt$out_dir, glue("filter_audit_{opt$out_prefix}.tsv")), sep = "\t")
print(audit)
