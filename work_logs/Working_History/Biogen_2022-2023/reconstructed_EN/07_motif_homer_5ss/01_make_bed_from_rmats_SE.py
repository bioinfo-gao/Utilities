#!/usr/bin/env python3
"""
07_motif_homer_5ss / step 1 -- build 5' splice site BED from rMATS exon-skipping events

[Goal]
    For significant SE (skipped exon) events, take a window of 5 bp on each side of the exon 3' end
    (the 5' splice site), plus a background window set from random exons, for HOMER motif enrichment.

[Position in the workflow]
    rMATS output of 01 → [this script: build BED] → 02_homer_and_sequences.sh

[Input]
    argv[1]  wildcard of rMATS directories (quote it); each contains SE.MATS.JCEC.txt
    argv[2]  annotation GTF (to sample background exons)
    argv[3]  output directory

[Output]
    <comparison>_rmats_SE.bed                foreground window of each comparison
    nearExon_matchedbG_window_10.bed         background window (shared by all comparisons)

[Steps]
    1. Per comparison: filter events by dPSI / FDR / reads; write the exon 3' end window as BED
    2. Sample 100000 random exons from the GTF and take windows the same way as background

[Filter]  |dPSI| >= 0.1, FDR < 0.05, largest of the four group read means > 50

[Usage]
    01_make_bed_from_rmats_SE.py '<rmats_dirs_glob>' <annotation.gtf> <out_dir>

[Source]
    Python 3 port of run.01.make_bed_file_from_rmats_SE_w_threholds.py and
    run.01.make_bed_file_matchedbG.py (motif_analysis_notes.txt; template written by a colleague,
    rerun by ZG on SMN2 compounds in 2023).
"""
import glob
import os
import sys

import pandas as pd   # Read tables and write BED

# Window width (bp), dPSI threshold, FDR threshold, minimum reads, number of background exons
WIN, THR_DPSI, THR_FDR, THR_MAXJC, N_BG = 10, 0.1, 0.05, 50, 100000

rm_glob, gtf, out = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)


# ---- Step 1: foreground -- significant SE events ----------------------------
for f in glob.glob(os.path.join(rm_glob, "SE.MATS.JCEC.txt")):
    d = pd.read_csv(f, sep="\t")

    # rMATS writes replicate reads as "12,15,9"; average first
    mean_counts = lambda col: col.astype(str).map(lambda s: sum(map(int, s.split(","))) / len(s.split(",")))
    jc = d[["IJC_SAMPLE_1", "IJC_SAMPLE_2", "SJC_SAMPLE_1", "SJC_SAMPLE_2"]].apply(mean_counts)

    keep = (d.IncLevelDifference.abs() >= THR_DPSI) & (d.FDR < THR_FDR) & (jc.max(axis=1) > THR_MAXJC)
    s = d[keep].copy()

    # Exon 3' end: exonEnd on the plus strand, exonStart_0base on the minus strand
    s["pos"] = s.apply(lambda r: r.exonEnd if r.strand == "+" else r.exonStart_0base, axis=1)
    s = s.drop_duplicates(["chr", "strand", "pos"])           # A site shared by several events is counted once

    # BED columns: chr, start, end, gene, dPSI, strand, FDR (window centered on the splice site)
    bed = pd.DataFrame({"chr": s.chr, "s": s.pos - WIN // 2, "e": s.pos + WIN // 2, "name": s.geneSymbol.str.strip('"'),
                        "dpsi": s.IncLevelDifference, "strand": s.strand, "fdr": s.FDR})

    # Comparison name from the path .../<comparison>/rmats/SE.MATS.JCEC.txt
    tag = os.path.basename(os.path.dirname(os.path.dirname(f)))
    bed.to_csv(os.path.join(out, f"{tag}_rmats_SE.bed"), sep="\t", header=False, index=False)
    print(tag, len(bed), "events")


# ---- Step 2: background -- random annotated exons ---------------------------
# Read only chromosome, feature type, start, end and strand from the GTF
g = pd.read_csv(gtf, sep="\t", comment="#", header=None, usecols=[0, 2, 3, 4, 6], names=["chr", "type", "start", "end", "strand"])
ex = g[g.type == "exon"].sample(n=N_BG, random_state=1)       # Fixed random seed for reproducibility
pos = ex.end.where(ex.strand == "+", ex.start)                # Also take the 3' end

pd.DataFrame({"chr": ex.chr, "s": pos - WIN // 2, "e": pos + WIN // 2, "n": "exon", "x": ".", "strand": ex.strand, "y": "."}) \
  .to_csv(os.path.join(out, f"nearExon_matchedbG_window_{WIN}.bed"), sep="\t", header=False, index=False)
