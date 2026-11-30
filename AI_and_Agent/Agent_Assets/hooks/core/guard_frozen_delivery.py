#!/usr/bin/env python3
"""PreToolUse/Write|Edit —— 冻结交付物的覆盖闸门。

口径(user directive 2026-11-30,取代原"凡 custom_research_report* 一律冻结"):
  最新日期的 custom_research_report_* 目录 = 用户审阅中的【工作目录】,不是交付目录 ⇒ 放行。
  只有用户说「审阅完毕/已审阅/审阅完成」且不附修改意见,该版才成为交付目录。
  只在【文件已存在】且属于以下之一时 ask:
    1. 交付目录旁有标记文件 .<目录名>.review_complete(上述最终版判定成立后由 agent 放置;
       放在目录外,避免标记随交付包发给客户);
    2. 同一项目里较旧日期的版本目录(旧版永远原样不动);
    3. superseded_for_comparison/ 归档。
新建文件一律不拦。
"""
import json, os, re, sys

LOG = os.path.expanduser("~/.claude/hooks/hook_errors.log")
DELIV_DIR = re.compile(r"^(.*?/)(custom_research_report[^/]*)/")
ARCHIVE_DIR = re.compile(r"/superseded_for_comparison/")
DATE = re.compile(r"(\d{8})$")


def _trace(tag):
    """每次被调用就留一行 —— 「hook 装好了」和「hook 在跑」是两件事,必须能分开验。"""
    try:
        import datetime, os as _os
        with open(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),
                                "hook_calls.log"), "a") as fh:
            fh.write(f"{datetime.datetime.now():%Y-%m-%d %H:%M:%S}  {tag}\n")
    except Exception:
        pass


def frozen_reason(path):
    """返回冻结原因;None = 放行。"""
    if not path or not os.path.exists(path):
        return None
    if ARCHIVE_DIR.search(path):
        return "归档目录 superseded_for_comparison/(原始记录,不改)"
    m = DELIV_DIR.search(path)
    if not m:
        return None
    parent, name = m.group(1), m.group(2)
    marker = os.path.join(parent, f".{name}.review_complete")
    if os.path.exists(marker):
        return f"{name}/ 旁有 .{name}.review_complete 标记 = 用户已审阅完毕的最终版"
    dm = DATE.search(name)
    if not dm:
        return None
    try:
        dates = [DATE.search(d).group(1) for d in os.listdir(parent)
                 if d.startswith("custom_research_report") and DATE.search(d)]
    except OSError:
        return None
    latest = max(dates) if dates else dm.group(1)
    if dm.group(1) < latest:
        return f"{name}/ 是旧版目录(最新为 {latest}),旧版永远原样不动"
    return None


def main():
    _trace("PreToolUse/Write-Edit")
    data = json.load(sys.stdin)
    ti = data.get("tool_input") or {}
    path = ti.get("file_path") or ti.get("notebook_path") or ""
    why = frozen_reason(path)
    if not why:
        sys.exit(0)
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "ask",
        "permissionDecisionReason":
            f"⚠ 正在覆盖冻结文件：\n  {path}\n原因：{why}\n\n"
            "最新日期且旁边无 .<目录名>.review_complete 标记的目录是审阅中的工作目录,可直接改;\n"
            "本文件不属于那种情况,需用户确认后才能改。"}}, ensure_ascii=False))
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        try:
            open(LOG, "a").write(f"[guard_frozen_delivery] {type(e).__name__}: {e}\n")
        except Exception:
            pass
        sys.exit(0)
