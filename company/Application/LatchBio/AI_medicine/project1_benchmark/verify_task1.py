"""Recompute every Task 1 number quoted in the benchmark write-up.
Usage: python verify_task1.py cell_metadata.csv counts_panel_60genes.csv"""
import sys, numpy as np, pandas as pd
m = pd.read_csv(sys.argv[1]); c = pd.read_csv(sys.argv[2]).set_index("barcode")
assert (m.barcode.values == c.index.values).all()
cl = m.leiden_cluster.values
print("cells", len(m), "| genes", c.shape[1], "| donors", m.donor.value_counts().to_dict())
print("nFeature>nCount:", int((m.nFeature_RNA > m.nCount_RNA).sum()),
      "| panel UMIs>nCount:", int((c.sum(axis=1).values > m.nCount_RNA.values).sum()))
t = m.groupby("leiden_cluster").agg(cells=("barcode","size"), med_nCount=("nCount_RNA","median"),
      med_nFeature=("nFeature_RNA","median"), med_pct_mt=("percent_mt","median"))
print(t.round(2).to_string())
print("c7 nCount ratio vs c0 %.2f, vs c1 %.2f" % (t.med_nCount[7]/t.med_nCount[0], t.med_nCount[7]/t.med_nCount[1]))
print("c7 nFeature ratio vs c0 %.2f, vs c1 %.2f" % (t.med_nFeature[7]/t.med_nFeature[0], t.med_nFeature[7]/t.med_nFeature[1]))
print("c7 share %.1f%%" % (100*(cl==7).mean()))
# Co-expression: T score = CD3D+CD3E UMIs >= 10 AND myeloid score = LYZ+S100A8+S100A9 UMIs >= 10
T = c[["CD3D","CD3E"]].sum(axis=1) >= 10; M = c[["LYZ","S100A8","S100A9"]].sum(axis=1) >= 10
print("co-expression %:", (100*(T & M).groupby(cl).mean()).round(1).to_dict())
# Library-size normalization (CP10k on panel total), Seurat-style log2FC
cp = c.div(c.sum(axis=1), axis=0) * 1e4
mean = cp.groupby(cl).mean()
print("genes where normalized c7 mean > max(c0,c1):", list(c.columns[(mean.loc[7] > mean.loc[[0,1]].max()).values]))
print("raw-count genes where c7 mean > max(c0,c1):", int((c.groupby(cl).mean().loc[7] > c.groupby(cl).mean().loc[[0,1]].max()).sum()), "/ 60")
print("normalized CD3E c0/c7/c1: %.1f / %.1f / %.1f" % tuple(mean.loc[[0,7,1],"CD3E"]))
print("normalized LYZ  c0/c7/c1: %.1f / %.1f / %.1f" % tuple(mean.loc[[0,7,1],"LYZ"]))
L = np.log1p(cp)
def lfc(k):
    a = np.expm1(L[cl==k]).mean(); b = np.expm1(L[cl!=k]).mean()
    return (np.log2(a+1) - np.log2(b+1)).sort_values(ascending=False)
for k in range(8): print("top markers c%d:" % k, lfc(k).head(5).round(2).to_dict())
