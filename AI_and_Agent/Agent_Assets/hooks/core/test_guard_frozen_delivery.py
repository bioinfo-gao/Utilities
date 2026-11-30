#!/usr/bin/env python3
"""guard_frozen_delivery 回归测试(2026-11-30 口径:最新日期目录=工作目录,放行)。"""
import json, os, subprocess, sys, tempfile

HOOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "guard_frozen_delivery.py")


def decision(path):
    out = subprocess.run([sys.executable, HOOK], input=json.dumps(
        {"tool_input": {"file_path": path}}), capture_output=True, text=True).stdout
    return "ask" if '"ask"' in out else "allow"


def touch(p):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w").close()
    return p


def main():
    t = tempfile.mkdtemp()
    proj = os.path.join(t, "46_proj")
    old = touch(f"{proj}/custom_research_report_20261126/R_1126.md")
    new = touch(f"{proj}/custom_research_report_20261127/R_1127.md")
    sub = touch(f"{proj}/custom_research_report_20261127/qc/a.tsv")
    arch = touch(f"{proj}/superseded_for_comparison/report/v1/R.md")
    other = touch(f"{proj}/docs/plan.md")
    solo = touch(f"{t}/p2/custom_research_report_supplementary_20261025/S.md")
    touch(f"{t}/p4/custom_research_report_20261101/.review_complete")
    fin = touch(f"{t}/p3/custom_research_report_20261027/F.md")
    touch(f"{t}/p3/.custom_research_report_20261027.review_complete")

    cases = [
        ("最新日期目录 = 工作目录", new, "allow"),
        ("最新目录的子目录", sub, "allow"),
        ("最新目录里新建文件", f"{proj}/custom_research_report_20261127/new.md", "allow"),
        ("旧版目录", old, "ask"),
        ("归档目录", arch, "ask"),
        ("非交付路径", other, "allow"),
        ("唯一的 supplementary 目录", solo, "allow"),
        ("旁有 .<目录名>.review_complete 的最终版", fin, "ask"),
        ("目录内的旧式标记不算", touch(f"{t}/p4/custom_research_report_20261101/G.md"), "allow"),
    ]
    bad = 0
    for name, p, want in cases:
        got = decision(p)
        ok = got == want
        bad += not ok
        print(f"{'PASS' if ok else 'FAIL'}  {name}: want={want} got={got}")
    print(f"{len(cases) - bad}/{len(cases)} passed")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
