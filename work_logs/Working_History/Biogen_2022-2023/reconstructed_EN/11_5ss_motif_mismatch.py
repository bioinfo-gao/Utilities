#!/usr/bin/env python3
"""5' splice-site (donor) sequence of each event vs the risdiplam/branaplam consensus AnGA|GTAAG: mismatch count,

11_5ss_motif_mismatch.py -- how many bases a 5' splice site differs from the drug consensus

[Goal]
    risdiplam / branaplam-type splicing modulators prefer the 5' splice site AnGA|GTAAG (| = exon/intron boundary).
    This script counts mismatches per event and relates them to PSI (percent spliced in, exon inclusion level)
    in the control condition: sites with many mismatches are often already almost fully included, leaving little room for dPSI.

[Position in the workflow]
    Event table (e.g. from rMATS SE results) → [this script] → 15_rasl_candidate_ranking.R (--motif)

[Input] events.tsv (tab-separated), columns:
    event_id, gene
    Either: seq (e.g. "AAGA|GTAAG", exon part 4-5 nt, intron part 5-6 nt)
            or chr, strand, donor_last_exon_base (then --fasta is required; sequence taken with samtools faidx)
    Optional: psi_ref (control PSI), dpsi

[Output]
    <out_prefix>_5ss_mismatch.tsv            one row per event
    <out_prefix>_5ss_mismatch_summary.tsv    summary by mismatch bin

[Steps]
    Step 1  sequence helpers: split, count mismatches, test NGA|GT, bin
    Step 2  fetch sequences from the genome by coordinate
    Step 3  main run(): read events → fill sequences → score each event → summarize
    Step 4  selftest()
    Step 5  command-line entry

[Coordinate definition]
    donor_last_exon_base = 1-based genomic coordinate of the last exon base before the donor GT (in transcript direction).
    It is the exon end on the plus strand and the exon start on the minus strand.
    For rMATS SE (0-based start): plus strand uses exonEnd, minus strand uses exonStart_0base + 1.

[What is sourced and what I decided]
    No code survived; rewritten from slides. The consensus, the definition "num. mismatch from AnGAGTAAG"
    and the three summary thresholds 0.5 / 0.8 / 0.3 come from the slides.
    My choices: n in the consensus never counts as a mismatch; mismatch bins 0-1 / 2-3 / >=4.

[Usage]
    python3 11_5ss_motif_mismatch.py events.tsv out_prefix [--fasta genome.fa]
            [--consensus ANGA|GTAAG] [--down_deg genes.txt]
    python3 11_5ss_motif_mismatch.py --selftest

[Source]
    04_Presentations/20230621_SMN2_analysis_plan.pptx, 202300914_SMN2_analysis_ZG*.pptx (mismatch vs PSI);
    HTT_OT_2022-11..2023-03 slides (donor sequences, used for self-test);
    2023_April_HTT_SM_discussion (overlap of NGA sites with down-regulated DEGs).
"""
import argparse
import csv
import subprocess
import sys
from collections import defaultdict

# IUPAC ambiguity code → allowed bases
IUPAC = {'A': 'A', 'C': 'C', 'G': 'G', 'T': 'T', 'R': 'AG', 'Y': 'CT', 'S': 'CG', 'W': 'AT', 'K': 'GT', 'M': 'AC',
         'B': 'CGT', 'D': 'AGT', 'H': 'ACT', 'V': 'ACG', 'N': 'ACGT'}
COMP = str.maketrans('ACGTNacgtn', 'TGCANtgcan')   # Complement table (for the minus strand)


# ---- Step 1: sequence helpers -----------------------------------------------

def split_site(s):
    """Split "AAGA|GTAAG" into ('AAGA', 'GTAAG'); upper-case, U replaced by T."""
    e, i = s.upper().replace('U', 'T').split('|')
    return e, i


def mismatches(seq, consensus):
    """Count positions where seq differs from the consensus, aligned at the exon|intron boundary; N in the consensus is ignored."""
    se, si = split_site(seq)
    ce, ci = split_site(consensus)
    if len(se) < len(ce) or len(si) < len(ci):
        raise ValueError(f'{seq}: needs >= {len(ce)} exonic and >= {len(ci)} intronic nt for consensus {consensus}')
    # Take the last bases of the exon part and the first of the intron part; compare position by position
    pairs = list(zip(se[-len(ce):], ce)) + list(zip(si[:len(ci)], ci))
    return sum(1 for b, c in pairs if c != 'N' and b not in IUPAC[c])


def nga_gt(seq):
    """Whether this is an NGA|GT site (last two exon bases GA, first two intron bases GT)."""
    se, si = split_site(seq)
    return len(se) >= 3 and se[-2:] == 'GA' and si[:2] == 'GT'


def mm_class(n):
    """Mismatch count → three bins."""
    return '0-1 (most enriched)' if n <= 1 else ('2-3' if n <= 3 else '>=4')


# ---- Step 2: fetch sequences from the genome --------------------------------

def fetch(fasta, rows, n_ex, n_in):
    """For each row return "n_ex nt of exon | n_in nt of intron" in transcript direction."""
    regions = []
    for r in rows:
        p = int(r['donor_last_exon_base'])
        if r['strand'] == '+':
            regions.append(f"{r['chr']}:{p - n_ex + 1}-{p + n_in}")
        else:                                  # Minus strand: the intron is on the lower-coordinate side
            regions.append(f"{r['chr']}:{p - n_in}-{p + n_ex - 1}")

    # Call samtools once and parse the returned FASTA in order
    out = subprocess.run(['samtools', 'faidx', fasta] + regions, check=True, capture_output=True, text=True).stdout
    seqs, cur = [], None
    for line in out.splitlines():
        if line.startswith('>'):
            if cur is not None:
                seqs.append(cur)
            cur = ''
        else:
            cur += line.strip().upper()
    seqs.append(cur)

    res = []
    for r, s in zip(rows, seqs):
        if r['strand'] == '-':
            s = s.translate(COMP)[::-1]        # Reverse complement
        res.append(s[:n_ex] + '|' + s[n_ex:])
    return res


def fnum(x):
    """Convert to float; None for empty or non-numeric values."""
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


# ---- Step 3: main workflow --------------------------------------------------

def run(a):
    rows = list(csv.DictReader(open(a.events), delimiter='\t'))

    # 3a. Fill rows without seq from the genome (one extra nt at each end)
    ce, ci = split_site(a.consensus)
    need = [r for r in rows if not r.get('seq')]
    if need:
        if not a.fasta:
            sys.exit('rows without "seq" need --fasta')
        for r, s in zip(need, fetch(a.fasta, need, len(ce) + 1, len(ci) + 1)):
            r['seq'] = s

    # 3b. Score each event and write the detail table; collect (psi_ref, dpsi, is NGA, is down) per bin
    down = set(open(a.down_deg).read().split()) if a.down_deg else None      # Optional: list of down-regulated genes
    cols = ['event_id', 'gene', 'seq', 'n_mismatch', 'mismatch_class', 'nga_gt', 'psi_ref', 'dpsi'] + (['in_down_deg'] if down is not None else [])
    agg = defaultdict(list)
    with open(a.out_prefix + '_5ss_mismatch.tsv', 'w', newline='') as fh:
        w = csv.writer(fh, delimiter='\t')
        w.writerow(cols)
        for r in rows:
            n = mismatches(r['seq'], a.consensus)
            rec = [r.get('event_id', ''), r.get('gene', ''), r['seq'], n, mm_class(n), int(nga_gt(r['seq'])), r.get('psi_ref', ''), r.get('dpsi', '')]
            if down is not None:
                rec.append(int(r.get('gene', '') in down))
            w.writerow(rec)
            agg[mm_class(n)].append((fnum(r.get('psi_ref')), fnum(r.get('dpsi')), nga_gt(r['seq']), down is not None and r.get('gene') in down))

    # 3c. Summary proportions per bin
    with open(a.out_prefix + '_5ss_mismatch_summary.tsv', 'w', newline='') as fh:
        w = csv.writer(fh, delimiter='\t')
        w.writerow(['mismatch_class', 'n_events', 'n_psi_ref', 'frac_psi_ref_lt_0.5', 'frac_psi_ref_gt_0.8', 'frac_abs_dpsi_gt_0.3', 'n_nga_gt', 'n_nga_gt_in_down_deg'])
        for k in ['0-1 (most enriched)', '2-3', '>=4']:
            v = agg.get(k, [])
            ps = [x[0] for x in v if x[0] is not None]
            ds = [x[1] for x in v if x[1] is not None]
            fr = lambda xs, f: round(sum(map(f, xs)) / len(xs), 3) if xs else ''   # Proportion meeting the condition
            w.writerow([k, len(v), len(ps), fr(ps, lambda x: x < 0.5), fr(ps, lambda x: x > 0.8), fr(ds, lambda x: abs(x) > 0.3),
                        sum(x[2] for x in v), sum(x[2] and x[3] for x in v) if down is not None else ''])
    print(open(a.out_prefix + '_5ss_mismatch_summary.tsv').read(), end='')


# ---- Step 4: self-test ------------------------------------------------------

def selftest():
    # Donor sequences from the slides: name → (sequence, expected mismatches, expected NGA|GT)
    cases = {'SMN2': ('GA|GTAAGT', 0, True), 'APLP2': ('GA|GTAAGT', 0, True), 'FOXM1-border': ('CA|GTAAGT', 1, False),
             'SLC25A17-inside': ('GA|GTAAGA', 0, True), 'SLC25A17-border': ('AG|GTTAAA', 4, False),
             'HTT': ('AGA|GTTAG', 1, True)}
    cons = 'GA|GTAAG'   # Slide sequences give only 2 exon bases, so only the -2..+5 core of AnGA|GTAAG is used
    bad = 0
    for g, (s, exp_n, exp_nga) in cases.items():
        # If the exon part is shorter than 3 nt, pad one N so that nga_gt can be evaluated
        n = mismatches(s, cons)
        ok = n == exp_n and nga_gt(s if len(split_site(s)[0]) >= 3 else 'N' + s) == exp_nga
        bad += not ok
        print(f'{g:16s} {s:11s} mismatches={n} (expected {exp_n})  NGA|GT={nga_gt("N" + s if len(split_site(s)[0]) < 3 else s)}  {"OK" if ok else "FAIL"}')
    # Edge case: any base at the n position is not a mismatch
    assert mismatches('AAGA|GTAAG', 'ANGA|GTAAG') == 0 and mismatches('ATGA|GTAAG', 'ANGA|GTAAG') == 0
    assert mismatches('CCCC|CCCCC', 'ANGA|GTAAG') == 8 and mismatches('CCCC|AAAAA', 'ANGA|GTAAG') == 6
    print('selftest', 'PASSED' if bad == 0 else f'FAILED ({bad})')
    return bad


# ---- Step 5: command-line entry ---------------------------------------------

if __name__ == '__main__':
    if '--selftest' in sys.argv:
        sys.exit(selftest())
    p = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    p.add_argument('events')
    p.add_argument('out_prefix')
    p.add_argument('--fasta')
    p.add_argument('--consensus', default='ANGA|GTAAG')
    p.add_argument('--down_deg')
    run(p.parse_args())
