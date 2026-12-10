#!/usr/bin/env python3
"""Parse MAJIQ (v1/v2) LSV type strings into one row per junction, so MAJIQ events can be compared with
rMATS/LeafCutter junction coordinates (the reason this was needed: HTT Ex49N was reported by MAJIQ as one complex LSV).

LSV type grammar, as used on the 2022-23 HTT slides and in the MAJIQ documentation:
  s|... or t|...      the reference exon is the Source (junctions leave it) or Target (junctions enter it)
  <a>e<b>.<c>o<d>     one junction: splice site a on the reference exon, connected to the b-th other exon at its site c,
                      that exon having d sites in total
  ...|i               the LSV also contains intron retention
Slide example (HTT, hg38, + strand): s|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4 with
  "Exons coords" 3212564-3213055;3213490-3213736;3213958-3214156  -> 6 junctions from ref site 1 to 2 exons, no IR.
"Exons coords" is NOT mapped to the b indices: on the same slides a target LSV of the same locus
(t|1e1.1o7|2e1.1o7|3e1.1o7|1e2.1o1) carries the identical, ascending exon list, so which coordinate is the reference exon
and how b is numbered cannot be read from the recovered material.  The list is passed through unchanged.
Usage: python3 12_majiq_lsv_type_parser.py majiq.tsv out.tsv      (columns used: "LSV ID", "LSV Type", optional
                                                                  "Exons coords"; voila tsv works as is)
       python3 12_majiq_lsv_type_parser.py --type 's|1e1.1o3|...'
       python3 12_majiq_lsv_type_parser.py --selftest
"""
import argparse, csv, re, sys

JUNC = re.compile(r'^(\d+)e(\d+)\.(\d+)o(\d+)$')


def parse(lsv_type, exons=None):
    tok = lsv_type.strip().split('|')
    if tok[0] not in ('s', 't'):
        raise ValueError(f'LSV type must start with s| or t|: {lsv_type}')
    ir = tok[-1] == 'i'
    juncs = tok[1:-1] if ir else tok[1:]
    rows = []
    for k, j in enumerate(juncs, 1):
        m = JUNC.match(j)
        if not m:
            raise ValueError(f'bad junction token {j!r} in {lsv_type}')
        a, b, c, d = map(int, m.groups())
        rows.append(dict(junction=k, token=j, ref_site=a, other_exon=b, other_site=c, other_exon_n_sites=d))
    summary = dict(direction='source' if tok[0] == 's' else 'target', n_junctions=len(juncs), intron_retention=ir,
                   n_other_exons=len({r['other_exon'] for r in rows}), n_ref_sites=len({r['ref_site'] for r in rows}),
                   binary=(len(juncs) + ir) == 2, exons_coords=exons or '')
    return summary, rows


def selftest():
    t = 's|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4'
    s, rows = parse(t)
    assert s == dict(direction='source', n_junctions=6, intron_retention=False, n_other_exons=2, n_ref_sites=1, binary=False,
                     exons_coords=''), s
    assert [(r['other_exon'], r['other_site'], r['other_exon_n_sites']) for r in rows] == \
        [(1, 1, 3), (1, 2, 3), (1, 3, 3), (2, 1, 4), (2, 3, 4), (2, 4, 4)]
    st, _ = parse('t|1e1.1o7|2e1.1o7|3e1.1o7|1e2.1o1')      # same locus, target side (slide)
    assert st['direction'] == 'target' and st['n_ref_sites'] == 3 and st['n_other_exons'] == 2
    s2, _ = parse('t|1e1.1o1|1e2.1o1|i')
    assert s2['intron_retention'] and s2['n_junctions'] == 2 and not s2['binary']
    s3, _ = parse('s|1e1.1o1|1e2.1o1')
    assert s3['binary']
    for r in rows:
        print(r)
    print(s); print('selftest PASSED')


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        selftest(); sys.exit(0)
    p = argparse.ArgumentParser()
    p.add_argument('infile', nargs='?'); p.add_argument('outfile', nargs='?')
    p.add_argument('--type')
    a = p.parse_args()
    if a.type:
        s, rows = parse(a.type); print(s)
        for r in rows: print(r)
        sys.exit(0)
    with open(a.infile) as fh, open(a.outfile, 'w', newline='') as out:
        rd = csv.DictReader((l for l in fh if not l.startswith('#')), delimiter='\t')
        w = None; n = 0
        for rec in rd:
            s, rows = parse(rec['LSV Type'], rec.get('Exons coords'))
            for r in rows:
                o = {'LSV ID': rec.get('LSV ID', ''), 'LSV Type': rec['LSV Type'], **s, **r}
                if w is None:
                    w = csv.DictWriter(out, fieldnames=list(o.keys()), delimiter='\t'); w.writeheader()
                w.writerow(o); n += 1
    print(f'{n} junction rows written to {a.outfile}')
