#!/usr/bin/env python3
"""amplicon_budget.py — 靶向 amplicon 测序的深度与费用估算器

用途  : 给定「要查的最低等位基因频率」，算每个位点需要多少 reads，再汇总成总 reads / 数据量 / 费用。
输入  : 全部走命令行参数；脚本不内置任何单价（没给单价 ⇒ 不估算费用，只报 reads）。
输出  : 打印一张可直接贴进文档的 markdown 表。
配套  : amplicon_seq_prep_depth_cost_1215_cn.md（口径与假设全文）

核心公式（见文档 §4）
  位点深度 N 满足：在真实频率 f 下，至少看到 k 条支持 reads 的概率 ≥ power
      P( Binomial(N, f) >= k ) >= power
  再除以 uniformity（最弱 amplicon 能拿到的平均深度比例）、除以 (1 - phix) 补 PhiX 占用。
"""
import argparse
import math
from scipy.stats import binom


def depth_needed(f, k, power):
    """最小 N 使 P(Binom(N,f) >= k) >= power。倍增 + 二分。"""
    lo, hi = k, k
    while binom.sf(k - 1, hi, f) < power:
        lo, hi = hi, hi * 2
        if hi > 10**9:
            raise SystemExit("f 太小或 k 太大：所需深度 > 1e9")
    while lo < hi:
        mid = (lo + hi) // 2
        if binom.sf(k - 1, mid, f) >= power:
            hi = mid
        else:
            lo = mid + 1
    return lo


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--samples", type=int, required=True, help="样本数（含对照与重复 PCR 之前的生物样本数）")
    ap.add_argument("--sites", type=int, required=True, help="amplicon 位点数（panel 大小）")
    ap.add_argument("--vaf", type=float, nargs="+", required=True, help="要检出的最低等位基因频率，可给多个，如 0.01 0.005 0.001")
    ap.add_argument("--min-support", type=int, default=5, help="判阳性所需最少支持 reads（默认 5）")
    ap.add_argument("--power", type=float, default=0.95, help="检出概率（默认 0.95）")
    ap.add_argument("--uniformity", type=float, default=0.2,
                    help="最弱 amplicon 拿到的平均深度比例（默认 0.2 = 假设，须用 pilot 实测替换）")
    ap.add_argument("--phix", type=float, default=0.10, help="PhiX 占用比例（默认 0.10，低多样性文库）")
    ap.add_argument("--pair-bp", type=int, default=300, help="每个 read pair 的碱基数（PE150 = 300）")
    ap.add_argument("--prep-per-sample", type=float, help="每样本 amplicon 建库单价（USD）。未给则不估算")
    ap.add_argument("--seq-per-million", type=float, help="每百万 reads 测序单价（USD）。未给则不估算")
    ap.add_argument("--qc-per-sample", type=float, help="每样本 Sample QC 单价（USD）。未给则不估算")
    ap.add_argument("--analysis-fixed", type=float, help="分析费用（USD，总额）。未给则不估算")
    a = ap.parse_args()

    print(f"samples={a.samples} sites={a.sites} min_support={a.min_support} power={a.power} "
          f"uniformity={a.uniformity} phix={a.phix}\n")
    hdr = ("| 目标 VAF | 位点所需深度（理想均匀） | 实际每位点平均深度（含 uniformity） "
           "| 总 read pairs（百万） | 数据量（Gb） |")
    print(hdr)
    print("| :--- | :---: | :---: | :---: | :---: |")
    for f in a.vaf:
        n = depth_needed(f, a.min_support, a.power)
        n_mean = math.ceil(n / a.uniformity)
        pairs = n_mean * a.sites * a.samples / (1 - a.phix)
        # 一个 read pair 同时覆盖 amplicon 两端；这里「深度」按 pair 计，1 pair = 1 次观测
        gb = pairs * a.pair_bp / 1e9
        print(f"| {f:g} | {n:,} | {n_mean:,} | {pairs/1e6:.2f} | {gb:.2f} |")

    given = {k: v for k, v in dict(prep=a.prep_per_sample, seq=a.seq_per_million,
                                  qc=a.qc_per_sample, analysis=a.analysis_fixed).items() if v is not None}
    print("\n费用：" + ("见下" if given else "未提供任何单价 ⇒ 不估算（脚本不内置价格）"))
    if given:
        print("\n| 目标 VAF | " + " | ".join(
            {"prep": "建库", "seq": "测序", "qc": "Sample QC", "analysis": "分析"}[k] for k in given) + " | 合计 |")
        print("| :--- | " + " | ".join(":---:" for _ in given) + " | :---: |")
        for f in a.vaf:
            n = depth_needed(f, a.min_support, a.power)
            pairs = math.ceil(n / a.uniformity) * a.sites * a.samples / (1 - a.phix)
            parts = {}
            if "prep" in given: parts["prep"] = given["prep"] * a.samples
            if "seq" in given: parts["seq"] = given["seq"] * pairs / 1e6
            if "qc" in given: parts["qc"] = given["qc"] * a.samples
            if "analysis" in given: parts["analysis"] = given["analysis"]
            print(f"| {f:g} | " + " | ".join(f"${v:,.0f}" for v in parts.values()) + f" | ${sum(parts.values()):,.0f} |")
        print("\n注：测序单价按「每百万 reads」套用到 read pairs 数；报价单口径是 reads 还是 pairs 未核实，"
              "若按 reads 计则 pairs×2。")


if __name__ == "__main__":
    main()
