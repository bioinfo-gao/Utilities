#!/usr/bin/env python3
"""
12_majiq_lsv_type_parser.py —— 把 MAJIQ 的 LSV 类型字符串拆成"一条 junction 一行"

【目标】
    MAJIQ 用一个字符串描述整个 LSV（local splicing variation，局部剪接变异），
    很难和 rMATS / LeafCutter 的逐条连接对照。当时的起因：MAJIQ 把 HTT Ex49N
    报成了一个复杂 LSV。

【在流程中的位置】
    01 的 MAJIQ 输出（voila tsv） → 【本脚本】 → 人工与另两个工具的坐标比对

【输入】  majiq.tsv，用到列 "LSV ID"、"LSV Type"，可选 "Exons coords"
【输出】  out.tsv，每条 junction 一行，带 LSV 级汇总字段

【LSV 类型语法】（按 2022-23 HTT 幻灯片与 MAJIQ 文档）
    s|... 或 t|...     参照外显子是 Source（连接从它发出）还是 Target（连接进入它）
    <a>e<b>.<c>o<d>    一条连接：参照外显子的第 a 个剪接位点，连到第 b 个其它外显子的
                       第 c 个位点，该外显子共有 d 个位点
    ...|i              LSV 还包含内含子保留 (intron retention)

    例（HTT, hg38, 正链）：
        s|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4
        = 参照位点 1 连到 2 个外显子，共 6 条连接，无内含子保留

【重要限制】
    "Exons coords" 不与编号 b 做对应：同一位点的 target LSV 带着完全相同的升序外显子列表，
    无法从现有材料判断哪个是参照外显子、b 如何编号。该列原样透传。

【步骤】
    步骤 1  parse()：解析一个类型字符串
    步骤 2  selftest()：用幻灯片例子核对
    步骤 3  命令行入口：单个字符串，或整张表

【用法】
    python3 12_majiq_lsv_type_parser.py majiq.tsv out.tsv
    python3 12_majiq_lsv_type_parser.py --type 's|1e1.1o3|...'
    python3 12_majiq_lsv_type_parser.py --selftest
"""
import argparse
import csv
import re
import sys

# 一条连接的格式：<a>e<b>.<c>o<d>
JUNC = re.compile(r'^(\d+)e(\d+)\.(\d+)o(\d+)$')


# ---- 步骤 1：解析 -------------------------------------------------------------

def parse(lsv_type, exons=None):
    """返回 (LSV 级汇总 dict, 每条连接的 dict 列表)。"""
    tok = lsv_type.strip().split('|')
    if tok[0] not in ('s', 't'):
        raise ValueError(f'LSV type must start with s| or t|: {lsv_type}')
    ir = tok[-1] == 'i'                                 # 末尾的 i = 含内含子保留
    juncs = tok[1:-1] if ir else tok[1:]                # 去掉方向和 i，剩下的都是连接

    rows = []
    for k, j in enumerate(juncs, 1):
        m = JUNC.match(j)
        if not m:
            raise ValueError(f'bad junction token {j!r} in {lsv_type}')
        a, b, c, d = map(int, m.groups())
        rows.append(dict(junction=k, token=j, ref_site=a, other_exon=b, other_site=c, other_exon_n_sites=d))

    # binary：总共只有两个选项（两条连接，或一条连接 + 内含子保留）
    summary = dict(direction='source' if tok[0] == 's' else 'target', n_junctions=len(juncs), intron_retention=ir,
                   n_other_exons=len({r['other_exon'] for r in rows}), n_ref_sites=len({r['ref_site'] for r in rows}),
                   binary=(len(juncs) + ir) == 2, exons_coords=exons or '')
    return summary, rows


# ---- 步骤 2：自测 -------------------------------------------------------------

def selftest():
    # HTT 的 source LSV
    t = 's|1e1.1o3|1e1.2o3|1e1.3o3|1e2.1o4|1e2.3o4|1e2.4o4'
    s, rows = parse(t)
    assert s == dict(direction='source', n_junctions=6, intron_retention=False, n_other_exons=2, n_ref_sites=1, binary=False,
                     exons_coords=''), s
    assert [(r['other_exon'], r['other_site'], r['other_exon_n_sites']) for r in rows] == \
        [(1, 1, 3), (1, 2, 3), (1, 3, 3), (2, 1, 4), (2, 3, 4), (2, 4, 4)]
    # 同一位点的 target 侧
    st, _ = parse('t|1e1.1o7|2e1.1o7|3e1.1o7|1e2.1o1')
    assert st['direction'] == 'target' and st['n_ref_sites'] == 3 and st['n_other_exons'] == 2
    # 含内含子保留
    s2, _ = parse('t|1e1.1o1|1e2.1o1|i')
    assert s2['intron_retention'] and s2['n_junctions'] == 2 and not s2['binary']
    # 二元事件
    s3, _ = parse('s|1e1.1o1|1e2.1o1')
    assert s3['binary']
    for r in rows:
        print(r)
    print(s)
    print('selftest PASSED')


# ---- 步骤 3：命令行入口 -------------------------------------------------------

if __name__ == '__main__':
    if '--selftest' in sys.argv:
        selftest()
        sys.exit(0)
    p = argparse.ArgumentParser()
    p.add_argument('infile', nargs='?')
    p.add_argument('outfile', nargs='?')
    p.add_argument('--type')
    a = p.parse_args()

    # 模式一：只解析命令行给的一个字符串
    if a.type:
        s, rows = parse(a.type)
        print(s)
        for r in rows:
            print(r)
        sys.exit(0)

    # 模式二：整张表。跳过 # 开头的注释行；表头在写第一行时确定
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
