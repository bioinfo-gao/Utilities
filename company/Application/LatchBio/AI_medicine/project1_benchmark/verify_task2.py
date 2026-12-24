"""Recompute every Task 2 number. Usage: python verify_task2.py mosdepth.summary.txt calls.vcf"""
import sys
from collections import Counter
depth = {l.split()[0]: l.split() for l in open(sys.argv[1]) if not l.startswith("chrom")}
auto = [f"chr{i}" for i in range(1,23)]
A = sum(int(depth[k][2]) for k in auto) / sum(int(depth[k][1]) for k in auto)
X, Y = float(depth["chrX"][3]), float(depth["chrY"][3])
print("autosomal mean %.2f | chrX %.2f (X/A %.3f) | chrY %.2f (Y/A %.3f)" % (A, X, X/A, Y, Y/A))
PAR = {"chrX": [(10001,2781479),(155701383,156030895)], "chrY": [(10001,2781479),(56887903,57217415)]}
grp = {}
for l in open(sys.argv[2]):
    if l.startswith("#"): continue
    f = l.rstrip("\n").split("\t"); chrom, pos = f[0], int(f[1])
    region = chrom if chrom == "chr7" else chrom + ("_PAR" if any(s<=pos<=e for s,e in PAR[chrom]) else "_nonPAR")
    grp.setdefault(region, []).append(f)
    if f[1] == "32389644": print("DMD call:", f[3], ">", f[4], f[7], f[9])
for k in ["chr7","chrX_PAR","chrX_nonPAR","chrY_nonPAR"]:
    g = Counter(r[9].split(":")[0] for r in grp.get(k, []))
    n = sum(g.values()); print("%-12s n=%4d  het=%3d  hom=%3d  het%%=%.2f" % (k, n, g["0/1"], g["1/1"], 100*g["0/1"]/n))
allx = grp["chrX_PAR"] + grp["chrX_nonPAR"]
print("chrX incl. PAR het%% = %.2f" % (100*sum(r[9].startswith("0/1") for r in allx)/len(allx)))
for r in grp["chrX_nonPAR"]:
    if r[9].startswith("0/1"): print("non-PAR het:", r[0], r[1], r[3]+">"+r[4], "QUAL", r[5], r[9])
