#!/usr/bin/env python3
"""5' splice-site (donor) sequence of each event vs the risdiplam/branaplam consensus AnGA|GTAAG: mismatch count,

11_5ss_motif_mismatch.py —— 5' 剪接位点与药物共识序列差几个碱基

【目标】
    risdiplam / branaplam 类剪接调节剂偏好 5' 剪接位点 AnGA|GTAAG（| = 外显子/内含子边界）。
    本脚本给每个事件数错配数，看它与对照条件下的 PSI（percent spliced in，外显子纳入比例）
    是什么关系：错配多的位点往往本来就几乎全纳入，dPSI 上升空间很小。

【在流程中的位置】
    事件表（如从 rMATS SE 结果整理） → 【本脚本】 → 15_rasl_candidate_ranking.R（--motif）

【输入】 events.tsv（制表符分隔），列：
    event_id, gene
    二选一：seq（如 "AAGA|GTAAG"，外显子部分 4-5 nt，内含子部分 5-6 nt）
            或 chr, strand, donor_last_exon_base（此时必须给 --fasta，用 samtools faidx 取序列）
    可选：psi_ref（对照 PSI）、dpsi

【输出】
    <out_prefix>_5ss_mismatch.tsv            每个事件一行
    <out_prefix>_5ss_mismatch_summary.tsv    按错配档汇总

【步骤】
    步骤 1  序列工具函数：切分、数错配、判 NGA|GT、分档
    步骤 2  按坐标从基因组取序列
    步骤 3  主流程 run()：读事件 → 补序列 → 逐事件打分 → 汇总
    步骤 4  自测 selftest()
    步骤 5  命令行入口

【坐标定义】
    donor_last_exon_base = 供体 GT 之前最后一个外显子碱基的 1-based 基因组坐标（按转录方向）。
    正链是外显子终点，负链是外显子起点。
    对 rMATS SE（起点是 0-based）：正链取 exonEnd，负链取 exonStart_0base + 1。

【哪些是依据、哪些是我定的】
    无代码留存，按幻灯片重写。共识序列、"num. mismatch from AnGAGTAAG" 的定义、
    0.5 / 0.8 / 0.3 三个汇总阈值来自幻灯片。
    自定的：共识里的 n 永不计错配；错配分档 0-1 / 2-3 / >=4。

【用法】
    python3 11_5ss_motif_mismatch.py events.tsv out_prefix [--fasta genome.fa]
            [--consensus ANGA|GTAAG] [--down_deg genes.txt]
    python3 11_5ss_motif_mismatch.py --selftest

【来源】
    04_Presentations/20230621_SMN2_analysis_plan.pptx、202300914_SMN2_analysis_ZG*.pptx（错配与 PSI 关系）；
    HTT_OT_2022-11..2023-03 幻灯片（供体序列，用作自测）；
    2023_April_HTT_SM_discussion（NGA 位点与下调 DEG 的交集问题）。
"""
import argparse
import csv
import subprocess
import sys
from collections import defaultdict

# IUPAC 简并码 → 允许的碱基
IUPAC = {'A': 'A', 'C': 'C', 'G': 'G', 'T': 'T', 'R': 'AG', 'Y': 'CT', 'S': 'CG', 'W': 'AT', 'K': 'GT', 'M': 'AC',
         'B': 'CGT', 'D': 'AGT', 'H': 'ACT', 'V': 'ACG', 'N': 'ACGT'}
COMP = str.maketrans('ACGTNacgtn', 'TGCANtgcan')   # 互补碱基表（负链用）


# ---- 步骤 1：序列工具函数 -----------------------------------------------------

def split_site(s):
    """"AAGA|GTAAG" → ('AAGA', 'GTAAG')；统一大写，U 换成 T。"""
    e, i = s.upper().replace('U', 'T').split('|')
    return e, i


def mismatches(seq, consensus):
    """以外显子|内含子边界对齐，数 seq 与共识不同的位置数；共识里的 N 不计。"""
    se, si = split_site(seq)
    ce, ci = split_site(consensus)
    if len(se) < len(ce) or len(si) < len(ci):
        raise ValueError(f'{seq}: needs >= {len(ce)} exonic and >= {len(ci)} intronic nt for consensus {consensus}')
    # 外显子部分取末尾几个、内含子部分取开头几个，逐位配对
    pairs = list(zip(se[-len(ce):], ce)) + list(zip(si[:len(ci)], ci))
    return sum(1 for b, c in pairs if c != 'N' and b not in IUPAC[c])


def nga_gt(seq):
    """是否为 NGA|GT 位点（外显子末两位 GA，内含子头两位 GT）。"""
    se, si = split_site(seq)
    return len(se) >= 3 and se[-2:] == 'GA' and si[:2] == 'GT'


def mm_class(n):
    """错配数 → 三档。"""
    return '0-1 (most enriched)' if n <= 1 else ('2-3' if n <= 3 else '>=4')


# ---- 步骤 2：从基因组取序列 ---------------------------------------------------

def fetch(fasta, rows, n_ex, n_in):
    """按每行坐标取"外显子 n_ex nt | 内含子 n_in nt"，按转录方向返回。"""
    regions = []
    for r in rows:
        p = int(r['donor_last_exon_base'])
        if r['strand'] == '+':
            regions.append(f"{r['chr']}:{p - n_ex + 1}-{p + n_in}")
        else:                                  # 负链：内含子在坐标更小的一侧
            regions.append(f"{r['chr']}:{p - n_in}-{p + n_ex - 1}")

    # 一次性调用 samtools，按顺序解析返回的 FASTA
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
            s = s.translate(COMP)[::-1]        # 反向互补
        res.append(s[:n_ex] + '|' + s[n_ex:])
    return res


def fnum(x):
    """转浮点数；空值或非数字返回 None。"""
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


# ---- 步骤 3：主流程 -----------------------------------------------------------

def run(a):
    rows = list(csv.DictReader(open(a.events), delimiter='\t'))

    # 3a. 没有 seq 的行，从基因组补齐（两端各多取 1 nt）
    ce, ci = split_site(a.consensus)
    need = [r for r in rows if not r.get('seq')]
    if need:
        if not a.fasta:
            sys.exit('rows without "seq" need --fasta')
        for r, s in zip(need, fetch(a.fasta, need, len(ce) + 1, len(ci) + 1)):
            r['seq'] = s

    # 3b. 逐事件打分并写明细表；同时按档收集 (psi_ref, dpsi, 是否NGA, 是否下调)
    down = set(open(a.down_deg).read().split()) if a.down_deg else None      # 可选：下调基因名单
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

    # 3c. 每一档的汇总比例
    with open(a.out_prefix + '_5ss_mismatch_summary.tsv', 'w', newline='') as fh:
        w = csv.writer(fh, delimiter='\t')
        w.writerow(['mismatch_class', 'n_events', 'n_psi_ref', 'frac_psi_ref_lt_0.5', 'frac_psi_ref_gt_0.8', 'frac_abs_dpsi_gt_0.3', 'n_nga_gt', 'n_nga_gt_in_down_deg'])
        for k in ['0-1 (most enriched)', '2-3', '>=4']:
            v = agg.get(k, [])
            ps = [x[0] for x in v if x[0] is not None]
            ds = [x[1] for x in v if x[1] is not None]
            fr = lambda xs, f: round(sum(map(f, xs)) / len(xs), 3) if xs else ''   # 满足条件的比例
            w.writerow([k, len(v), len(ps), fr(ps, lambda x: x < 0.5), fr(ps, lambda x: x > 0.8), fr(ds, lambda x: abs(x) > 0.3),
                        sum(x[2] for x in v), sum(x[2] and x[3] for x in v) if down is not None else ''])
    print(open(a.out_prefix + '_5ss_mismatch_summary.tsv').read(), end='')


# ---- 步骤 4：自测 -------------------------------------------------------------

def selftest():
    # 幻灯片上的供体序列：名称 → (序列, 预期错配数, 预期是否 NGA|GT)
    cases = {'SMN2': ('GA|GTAAGT', 0, True), 'APLP2': ('GA|GTAAGT', 0, True), 'FOXM1-border': ('CA|GTAAGT', 1, False),
             'SLC25A17-inside': ('GA|GTAAGA', 0, True), 'SLC25A17-border': ('AG|GTTAAA', 4, False),
             'HTT': ('AGA|GTTAG', 1, True)}
    cons = 'GA|GTAAG'   # 幻灯片序列只给了 2 个外显子碱基，故只用 AnGA|GTAAG 的 -2..+5 核心
    bad = 0
    for g, (s, exp_n, exp_nga) in cases.items():
        # 外显子部分不足 3 nt 时补一个 N，使 nga_gt 可判
        n = mismatches(s, cons)
        ok = n == exp_n and nga_gt(s if len(split_site(s)[0]) >= 3 else 'N' + s) == exp_nga
        bad += not ok
        print(f'{g:16s} {s:11s} mismatches={n} (expected {exp_n})  NGA|GT={nga_gt("N" + s if len(split_site(s)[0]) < 3 else s)}  {"OK" if ok else "FAIL"}')
    # 边界情况：n 位任意碱基都不算错配
    assert mismatches('AAGA|GTAAG', 'ANGA|GTAAG') == 0 and mismatches('ATGA|GTAAG', 'ANGA|GTAAG') == 0
    assert mismatches('CCCC|CCCCC', 'ANGA|GTAAG') == 8 and mismatches('CCCC|AAAAA', 'ANGA|GTAAG') == 6
    print('selftest', 'PASSED' if bad == 0 else f'FAILED ({bad})')
    return bad


# ---- 步骤 5：命令行入口 -------------------------------------------------------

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
