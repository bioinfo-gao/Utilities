#!/usr/bin/env python3
"""5' splice-site (donor) sequence of each event vs the risdiplam/branaplam consensus AnGA|GTAAG: mismatch count,
mismatch class, NGA|GT flag, and its relation to the control-condition PSI.

Reconstructed from slides (no code survived):
  - 04_Presentations/20230621_SMN2_analysis_plan.pptx and 202300914_SMN2_analysis_ZG*.pptx (2023):
      "num. mismatch from AnGAGTAAG" at positions -5..-1 | +1..+5; classes "Most enriched / 3-mismatch / 5-mismatch";
      "Genes with mismatches often have high PSI in DMSO": < 2 mismatches -> often PSI_ref < 0.5 and dPSI > 0.3;
      > 3 mismatches -> mostly PSI_ref > 0.8, i.e. only ~0.2 dPSI room (canonical G|GT sites).
  - HTT_OT_2022-11..2023-03 slides: on/off-target donor sequences (used as the built-in self-test below).
  - 2023_April_HTT_SM_discussion slide: "How many DEGs have a splicing change - especially with the NGA 5' splice site
      containing poison exons" -> nga_gt flag (-3..-1 = NGA and +1..+2 = GT) and optional overlap with down-regulated DEGs.
Choices that are mine (not recorded): n in the consensus never counts as a mismatch; mismatch bins 0-1 / 2-3 / >=4 for the
summary; the summary thresholds 0.5 / 0.8 / 0.3 are the ones quoted on the slide.

Coordinates: donor_last_exon_base = 1-based genomic position of the LAST exonic base before the donor GT, in transcript sense
(+ strand: exon end; - strand: exon start).  For rMATS SE (0-based starts) that is exonEnd on +, exonStart_0base + 1 on -.
Input TSV columns: event_id, gene, and EITHER seq (e.g. "AAGA|GTAAG", exon part 4-5 nt, intron part 5-6 nt)
                   OR chr, strand, donor_last_exon_base (then --fasta is required; uses `samtools faidx`).
                   Optional: psi_ref (control PSI), dpsi.
Usage: python3 11_5ss_motif_mismatch.py events.tsv out_prefix [--fasta genome.fa] [--consensus ANGA|GTAAG]
                                         [--down_deg genes.txt]
       python3 11_5ss_motif_mismatch.py --selftest
"""
import argparse, csv, subprocess, sys
from collections import defaultdict

IUPAC = {'A': 'A', 'C': 'C', 'G': 'G', 'T': 'T', 'R': 'AG', 'Y': 'CT', 'S': 'CG', 'W': 'AT', 'K': 'GT', 'M': 'AC',
         'B': 'CGT', 'D': 'AGT', 'H': 'ACT', 'V': 'ACG', 'N': 'ACGT'}
COMP = str.maketrans('ACGTNacgtn', 'TGCANtgcan')


def split_site(s):
    e, i = s.upper().replace('U', 'T').split('|')
    return e, i


def mismatches(seq, consensus):
    """Count positions where seq differs from the consensus, aligned at the exon|intron boundary; N in consensus is free."""
    se, si = split_site(seq); ce, ci = split_site(consensus)
    if len(se) < len(ce) or len(si) < len(ci):
        raise ValueError(f'{seq}: needs >= {len(ce)} exonic and >= {len(ci)} intronic nt for consensus {consensus}')
    pairs = list(zip(se[-len(ce):], ce)) + list(zip(si[:len(ci)], ci))
    return sum(1 for b, c in pairs if c != 'N' and b not in IUPAC[c])


def nga_gt(seq):
    se, si = split_site(seq)
    return len(se) >= 3 and se[-2:] == 'GA' and si[:2] == 'GT'


def mm_class(n):
    return '0-1 (most enriched)' if n <= 1 else ('2-3' if n <= 3 else '>=4')


def fetch(fasta, rows, n_ex, n_in):
    regions = []
    for r in rows:
        p = int(r['donor_last_exon_base'])
        if r['strand'] == '+':
            regions.append(f"{r['chr']}:{p - n_ex + 1}-{p + n_in}")
        else:
            regions.append(f"{r['chr']}:{p - n_in}-{p + n_ex - 1}")
    out = subprocess.run(['samtools', 'faidx', fasta] + regions, check=True, capture_output=True, text=True).stdout
    seqs, cur = [], None
    for line in out.splitlines():
        if line.startswith('>'):
            if cur is not None: seqs.append(cur)
            cur = ''
        else:
            cur += line.strip().upper()
    seqs.append(cur)
    res = []
    for r, s in zip(rows, seqs):
        if r['strand'] == '-':
            s = s.translate(COMP)[::-1]
        res.append(s[:n_ex] + '|' + s[n_ex:])
    return res


def fnum(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


def run(a):
    rows = list(csv.DictReader(open(a.events), delimiter='\t'))
    ce, ci = split_site(a.consensus)
    need = [r for r in rows if not r.get('seq')]
    if need:
        if not a.fasta:
            sys.exit('rows without "seq" need --fasta')
        for r, s in zip(need, fetch(a.fasta, need, len(ce) + 1, len(ci) + 1)):
            r['seq'] = s
    down = set(open(a.down_deg).read().split()) if a.down_deg else None
    cols = ['event_id', 'gene', 'seq', 'n_mismatch', 'mismatch_class', 'nga_gt', 'psi_ref', 'dpsi'] + (['in_down_deg'] if down is not None else [])
    agg = defaultdict(list)
    with open(a.out_prefix + '_5ss_mismatch.tsv', 'w', newline='') as fh:
        w = csv.writer(fh, delimiter='\t'); w.writerow(cols)
        for r in rows:
            n = mismatches(r['seq'], a.consensus)
            rec = [r.get('event_id', ''), r.get('gene', ''), r['seq'], n, mm_class(n), int(nga_gt(r['seq'])), r.get('psi_ref', ''), r.get('dpsi', '')]
            if down is not None:
                rec.append(int(r.get('gene', '') in down))
            w.writerow(rec)
            agg[mm_class(n)].append((fnum(r.get('psi_ref')), fnum(r.get('dpsi')), nga_gt(r['seq']), down is not None and r.get('gene') in down))
    with open(a.out_prefix + '_5ss_mismatch_summary.tsv', 'w', newline='') as fh:
        w = csv.writer(fh, delimiter='\t')
        w.writerow(['mismatch_class', 'n_events', 'n_psi_ref', 'frac_psi_ref_lt_0.5', 'frac_psi_ref_gt_0.8', 'frac_abs_dpsi_gt_0.3', 'n_nga_gt', 'n_nga_gt_in_down_deg'])
        for k in ['0-1 (most enriched)', '2-3', '>=4']:
            v = agg.get(k, []); ps = [x[0] for x in v if x[0] is not None]; ds = [x[1] for x in v if x[1] is not None]
            fr = lambda xs, f: round(sum(map(f, xs)) / len(xs), 3) if xs else ''
            w.writerow([k, len(v), len(ps), fr(ps, lambda x: x < 0.5), fr(ps, lambda x: x > 0.8), fr(ds, lambda x: abs(x) > 0.3),
                        sum(x[2] for x in v), sum(x[2] and x[3] for x in v) if down is not None else ''])
    print(open(a.out_prefix + '_5ss_mismatch_summary.tsv').read(), end='')


def selftest():
    # donor sequences as written on the HTT_OT / Bioinformatics_consideration slides (2022-10..2023-03)
    cases = {'SMN2': ('GA|GTAAGT', 0, True), 'APLP2': ('GA|GTAAGT', 0, True), 'FOXM1-border': ('CA|GTAAGT', 1, False),
             'SLC25A17-inside': ('GA|GTAAGA', 0, True), 'SLC25A17-border': ('AG|GTTAAA', 4, False),
             'HTT': ('AGA|GTTAG', 1, True)}
    cons = 'GA|GTAAG'   # the slide sequences carry only 2 exonic nt, so the test uses the -2..+5 core of AnGA|GTAAG
    bad = 0
    for g, (s, exp_n, exp_nga) in cases.items():
        n = mismatches(s, cons); ok = n == exp_n and nga_gt(s if len(split_site(s)[0]) >= 3 else 'N' + s) == exp_nga
        bad += not ok
        print(f'{g:16s} {s:11s} mismatches={n} (expected {exp_n})  NGA|GT={nga_gt("N" + s if len(split_site(s)[0]) < 3 else s)}  {"OK" if ok else "FAIL"}')
    assert mismatches('AAGA|GTAAG', 'ANGA|GTAAG') == 0 and mismatches('ATGA|GTAAG', 'ANGA|GTAAG') == 0
    assert mismatches('CCCC|CCCCC', 'ANGA|GTAAG') == 8 and mismatches('CCCC|AAAAA', 'ANGA|GTAAG') == 6   # n is free
    print('selftest', 'PASSED' if bad == 0 else f'FAILED ({bad})'); return bad


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        sys.exit(selftest())
    p = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    p.add_argument('events'); p.add_argument('out_prefix')
    p.add_argument('--fasta'); p.add_argument('--consensus', default='ANGA|GTAAG'); p.add_argument('--down_deg')
    run(p.parse_args())
