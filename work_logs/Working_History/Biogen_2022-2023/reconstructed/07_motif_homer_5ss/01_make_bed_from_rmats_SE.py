#!/usr/bin/env python3
"""
07_motif_homer_5ss / 第 1 步 —— 从 rMATS 外显子跳跃事件生成 5' 剪接位点 BED

【目标】
    取显著 SE（skipped exon，外显子跳跃）事件中该外显子 3' 端（即 5' 剪接位点）
    前后各 5 bp 的窗口，再生成一份随机外显子的背景窗口，供 HOMER 做 motif 富集。

【在流程中的位置】
    01 的 rMATS 输出 → 【本脚本：生成 BED】 → 02_homer_and_sequences.sh

【输入】
    argv[1]  rMATS 目录的通配符（需加引号），每个目录内有 SE.MATS.JCEC.txt
    argv[2]  注释 GTF（用来抽背景外显子）
    argv[3]  输出目录

【输出】
    <对比名>_rmats_SE.bed                    每个对比的前景窗口
    nearExon_matchedbG_window_10.bed         背景窗口（所有对比共用）

【步骤】
    1. 逐个对比：按 dPSI / FDR / 读段数筛事件，取外显子 3' 端窗口写 BED
    2. 从 GTF 随机抽 100000 个外显子，用同样方式取窗口作背景

【筛选口径】  |dPSI| >= 0.1，FDR < 0.05，四组读段均值中的最大者 > 50

【用法】
    01_make_bed_from_rmats_SE.py '<rmats_dirs_glob>' <annotation.gtf> <out_dir>

【来源】
    Python 3 移植自 run.01.make_bed_file_from_rmats_SE_w_threholds.py 与
    run.01.make_bed_file_matchedbG.py（motif_analysis_notes.txt；同事写的模板，
    ZG 2023 年对 SMN2 化合物重跑）。
"""
import glob
import os
import sys

import pandas as pd   # 读表与写 BED

# 窗口宽度(bp)、dPSI 阈值、FDR 阈值、读段数下限、背景外显子数
WIN, THR_DPSI, THR_FDR, THR_MAXJC, N_BG = 10, 0.1, 0.05, 50, 100000

rm_glob, gtf, out = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)


# ---- 步骤 1：前景 —— 显著 SE 事件 --------------------------------------------
for f in glob.glob(os.path.join(rm_glob, "SE.MATS.JCEC.txt")):
    d = pd.read_csv(f, sep="\t")

    # rMATS 把各重复的读段数写成 "12,15,9"，先求平均
    mean_counts = lambda col: col.astype(str).map(lambda s: sum(map(int, s.split(","))) / len(s.split(",")))
    jc = d[["IJC_SAMPLE_1", "IJC_SAMPLE_2", "SJC_SAMPLE_1", "SJC_SAMPLE_2"]].apply(mean_counts)

    keep = (d.IncLevelDifference.abs() >= THR_DPSI) & (d.FDR < THR_FDR) & (jc.max(axis=1) > THR_MAXJC)
    s = d[keep].copy()

    # 外显子的 3' 端：正链是 exonEnd，负链是 exonStart_0base
    s["pos"] = s.apply(lambda r: r.exonEnd if r.strand == "+" else r.exonStart_0base, axis=1)
    s = s.drop_duplicates(["chr", "strand", "pos"])           # 多个事件共用同一位点时只算一次

    # BED 列：chr, 起, 止, 基因名, dPSI, 链, FDR（窗口以剪接位点为中心）
    bed = pd.DataFrame({"chr": s.chr, "s": s.pos - WIN // 2, "e": s.pos + WIN // 2, "name": s.geneSymbol.str.strip('"'),
                        "dpsi": s.IncLevelDifference, "strand": s.strand, "fdr": s.FDR})

    # 对比名取自路径 .../<对比名>/rmats/SE.MATS.JCEC.txt
    tag = os.path.basename(os.path.dirname(os.path.dirname(f)))
    bed.to_csv(os.path.join(out, f"{tag}_rmats_SE.bed"), sep="\t", header=False, index=False)
    print(tag, len(bed), "events")


# ---- 步骤 2：背景 —— 随机注释外显子 ------------------------------------------
# 只读 GTF 的染色体、特征类型、起、止、链五列
g = pd.read_csv(gtf, sep="\t", comment="#", header=None, usecols=[0, 2, 3, 4, 6], names=["chr", "type", "start", "end", "strand"])
ex = g[g.type == "exon"].sample(n=N_BG, random_state=1)       # 固定随机种子，结果可复现
pos = ex.end.where(ex.strand == "+", ex.start)                # 同样取 3' 端

pd.DataFrame({"chr": ex.chr, "s": pos - WIN // 2, "e": pos + WIN // 2, "n": "exon", "x": ".", "strand": ex.strand, "y": "."}) \
  .to_csv(os.path.join(out, f"nearExon_matchedbG_window_{WIN}.bed"), sep="\t", header=False, index=False)
