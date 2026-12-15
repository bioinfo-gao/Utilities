import pandas as pd, numpy as np, sys
m=pd.read_csv(sys.argv[1]); c=pd.read_csv(sys.argv[2]).set_index('barcode')
assert (m.barcode.values==c.index.values).all()
rng=np.random.default_rng(417)
# saturating genes-vs-UMI curve: ~7k UMI -> ~2.2k genes (10x 3' v3 PBMC), lognormal noise
nf=7.0*m.nCount_RNA.values**0.65*np.exp(rng.normal(0,0.06,len(m)))
nf=np.round(nf).astype(int)
panel_det=(c>0).sum(axis=1).values
nf=np.clip(nf, np.maximum(panel_det,200), m.nCount_RNA.values)
out=m.copy(); out['nFeature_RNA']=nf
out.to_csv(sys.argv[3],index=False)
print('violations nF>nC', (out.nFeature_RNA>out.nCount_RNA).sum(), ' nF<panel_det', (out.nFeature_RNA<panel_det).sum())
print('changed cols:', [k for k in m.columns if not (m[k]==out[k]).all()])
g=out.groupby('leiden_cluster')
t=g.agg(n=('barcode','size'),nC=('nCount_RNA','median'),nF=('nFeature_RNA','median'),mt=('percent_mt','median'))
t['ratio']=(out.nFeature_RNA/out.nCount_RNA).groupby(out.leiden_cluster).median().round(3)
print(t)
print('nF ratio c7/c0 %.2f  c7/c1 %.2f'%(t.nF[7]/t.nF[0], t.nF[7]/t.nF[1]))
print('overall median nF',out.nFeature_RNA.median(),'range',out.nFeature_RNA.min(),out.nFeature_RNA.max())
