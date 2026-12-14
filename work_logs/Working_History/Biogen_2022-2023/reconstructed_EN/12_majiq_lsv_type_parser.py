#!/usr/bin/env python3
"""
12_majiq_lsv_type_parser.py -- split MAJIQ LSV type strings into "one junction per row"

[Goal]
    MAJIQ describes a whole LSV (local splicing variation) with one string,
    which is hard to compare with the per-junction output of rMATS / LeafCutter. The trigger then: MAJIQ
    reported HTT Ex49N as a complex LSV.

[Position in the workflow]
    MAJIQ output of 01 (voila tsv) → [this script] → manual comparison of coordinates with the other two tools

[Input]  majiq.tsv; columns used: "LSV ID", "LSV Type", optional "Exons coords"
[Output]  out.tsv, one row per junction, with LSV-level summary fields

[LSV type grammar]  (from the 2022-23 HTT slides and the MAJIQ documentation)
    s|... or t|...     the reference exon is Source (junctions leave it) or Target (junctions enter it)
    <a>e<b>.<c>o<d>    one junction: from splice site a of the reference exon to splice site c
                       of the b-th other exon, which has d splice sites in total
    ...|i              the LSV also contains intron retention

    Example (HTT, hg38, plus strand):
        s|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4
        = reference site 1 connects to 2 exons, 6 junctions in total, no intron retention

[Important limitation]
    "Exons coords" is not mapped to index b: target LSVs at the same site carry an identical ascending exon list,
    and the available material cannot tell which is the reference exon or how b is numbered. The column is passed through.

[Steps]
    Step 1  parse(): parse one type string
    Step 2  selftest(): check against the slide examples
    Step 3  command-line entry: a single string, or a whole table

[Usage]
    python3 12_majiq_lsv_type_parser.py majiq.tsv out.tsv
    python3 12_majiq_lsv_type_parser.py --type 's|1e1.1o3|...'
    python3 12_majiq_lsv_type_parser.py --selftest
"""
import argparse
import csv
import re
import sys

# Format of one junction: <a>e<b>.<c>o<d>
JUNC = re.compile(r'^(\d+)e(\d+)\.(\d+)o(\d+)$')


# ---- Step 1: parsing --------------------------------------------------------

def parse(lsv_type, exons=None):
    """Return (LSV-level summary dict, list of per-junction dicts)."""
    tok = lsv_type.strip().split('|')
    if tok[0] not in ('s', 't'):
        raise ValueError(f'LSV type must start with s| or t|: {lsv_type}')
    ir = tok[-1] == 'i'                                 # A trailing i = intron retention included
    juncs = tok[1:-1] if ir else tok[1:]                # After removing direction and i, what remains are junctions

    rows = []
    for k, j in enumerate(juncs, 1):
        m = JUNC.match(j)
        if not m:
            raise ValueError(f'bad junction token {j!r} in {lsv_type}')
        a, b, c, d = map(int, m.groups())
        rows.append(dict(junction=k, token=j, ref_site=a, other_exon=b, other_site=c, other_exon_n_sites=d))

    # binary: only two choices in total (two junctions, or one junction + intron retention)
    summary = dict(direction='source' if tok[0] == 's' else 'target', n_junctions=len(juncs), intron_retention=ir,
                   n_other_exons=len({r['other_exon'] for r in rows}), n_ref_sites=len({r['ref_site'] for r in rows}),
                   binary=(len(juncs) + ir) == 2, exons_coords=exons or '')
    return summary, rows


# ---- Step 2: self-test ------------------------------------------------------

def selftest():
    # HTT source LSV
    t = 's|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4'
    s, rows = parse(t)
    assert s == dict(direction='source', n_junctions=6, intron_retention=False, n_other_exons=2, n_ref_sites=1, binary=False,
                     exons_coords=''), s
    assert [(r['other_exon'], r['other_site'], r['other_exon_n_sites']) for r in rows] == \
        [(1, 1, 3), (1, 2, 3), (1, 3, 3), (2, 1, 4), (2, 3, 4), (2, 4, 4)]
    # Target side of the same site
    st, _ = parse('t|1e1.1o7|2e1.1o7|3e1.1o7|1e2.1o1')
    assert st['direction'] == 'target' and st['n_ref_sites'] == 3 and st['n_other_exons'] == 2
    # With intron retention
    s2, _ = parse('t|1e1.1o1|1e2.1o1|i')
    assert s2['intron_retention'] and s2['n_junctions'] == 2 and not s2['binary']
    # Binary event
    s3, _ = parse('s|1e1.1o1|1e2.1o1')
    assert s3['binary']
    for r in rows:
        print(r)
    print(s)
    print('selftest PASSED')


# ---- Step 3: command-line entry ---------------------------------------------

if __name__ == '__main__':
    if '--selftest' in sys.argv:
        selftest()
        sys.exit(0)
    p = argparse.ArgumentParser()
    p.add_argument('infile', nargs='?')
    p.add_argument('outfile', nargs='?')
    p.add_argument('--type')
    a = p.parse_args()

    # Mode 1: parse only the string given on the command line
    if a.type:
        s, rows = parse(a.type)
        print(s)
        for r in rows:
            print(r)
        sys.exit(0)

    # Mode 2: a whole table. Skip comment lines starting with #; the header is fixed when the first row is written
    with open(a.infile) as fh, open(a.outfile, 'w', newline='') as out:
        rd = csv.DictReader((l for l in fh if not l.startswith('#')), delimiter='\t')
        w = None
        n = 0
        for rec in rd:
            s, rows = parse(rec['LSV Type'], rec.get('Exons coords'))
            for r in rows:
                o = {'LSV ID': rec.get('LSV ID', ''), 'LSV Type': rec['LSV Type'], **s, **r}
                if w is None:
                    w = csv.DictWriter(out, fieldnames=list(o.keys()), delimiter='\t')
                    w.writeheader()
                w.writerow(o)
                n += 1
    print(f'{n} junction rows written to {a.outfile}')
