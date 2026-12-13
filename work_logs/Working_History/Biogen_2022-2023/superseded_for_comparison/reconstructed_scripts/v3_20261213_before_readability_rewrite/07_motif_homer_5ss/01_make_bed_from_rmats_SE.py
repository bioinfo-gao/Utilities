#!/usr/bin/env python3
"""Windows around the 5' splice site (3' end of the cassette exon) of significant rMATS SE events, + matched background.
Python-3 port of run.01.make_bed_file_from_rmats_SE_w_threholds.py and run.01.make_bed_file_matchedbG.py
(motif_analysis_notes.txt, colleague-written template that ZG re-ran for SMN2 compounds, 2023).
Usage: 01_make_bed_from_rmats_SE.py '<rmats_dirs_glob>' <annotation.gtf> <out_dir>
"""
import glob, os, sys
import pandas as pd
WIN, THR_DPSI, THR_FDR, THR_MAXJC, N_BG = 10, 0.1, 0.05, 50, 100000
rm_glob, gtf, out = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)
for f in glob.glob(os.path.join(rm_glob, "SE.MATS.JCEC.txt")):
    d = pd.read_csv(f, sep="\t")
    mean_counts = lambda col: col.astype(str).map(lambda s: sum(map(int, s.split(","))) / len(s.split(",")))
    jc = d[["IJC_SAMPLE_1", "IJC_SAMPLE_2", "SJC_SAMPLE_1", "SJC_SAMPLE_2"]].apply(mean_counts)
    keep = (d.IncLevelDifference.abs() >= THR_DPSI) & (d.FDR < THR_FDR) & (jc.max(axis=1) > THR_MAXJC)
    s = d[keep].copy()
    # exon 3' end: exonEnd on + strand, exonStart_0base on - strand
    s["pos"] = s.apply(lambda r: r.exonEnd if r.strand == "+" else r.exonStart_0base, axis=1)
    s = s.drop_duplicates(["chr", "strand", "pos"])
    bed = pd.DataFrame({"chr": s.chr, "s": s.pos - WIN // 2, "e": s.pos + WIN // 2, "name": s.geneSymbol.str.strip('"'),
                        "dpsi": s.IncLevelDifference, "strand": s.strand, "fdr": s.FDR})
    tag = os.path.basename(os.path.dirname(os.path.dirname(f)))   # .../<comparison>/rmats/SE.MATS.JCEC.txt
    bed.to_csv(os.path.join(out, f"{tag}_rmats_SE.bed"), sep="\t", header=False, index=False)
    print(tag, len(bed), "events")
# background: random annotated exons, same window around the exon 3' end
g = pd.read_csv(gtf, sep="\t", comment="#", header=None, usecols=[0, 2, 3, 4, 6], names=["chr", "type", "start", "end", "strand"])
ex = g[g.type == "exon"].sample(n=N_BG, random_state=1)
pos = ex.end.where(ex.strand == "+", ex.start)
pd.DataFrame({"chr": ex.chr, "s": pos - WIN // 2, "e": pos + WIN // 2, "n": "exon", "x": ".", "strand": ex.strand, "y": "."}) \
  .to_csv(os.path.join(out, f"nearExon_matchedbG_window_{WIN}.bed"), sep="\t", header=False, index=False)
