#!/usr/bin/env python3
"""检查 Markdown 里每个大写缩写【首次出现】时是否给了英文全称。用法: check_abbrev.py FILE...

通过条件: 首次出现处之后 160 字符内(或之前 90 字符内)有英文词组,其词首字母依次拼出该缩写。
只给中文释义不算。自造代号(如把网页 "Interested in Applying" 记作 IA)同样会被报出:应直接写全名。
代码块/行内代码/URL 不查。退出码 1 = 有未展开的缩写。
"""
import re, sys

# 不是缩写,或人人皆知的文件格式/单位/地址州码;拿不准的一律不要加进来
SKIP = set("AM PM PDF AI ID OK QQ USB MA ACCOUNT MESSAGES MY FREE NOV ORGANIZED ALLIANCE YYYY MM DD "
           "CT ZG UID README TODO NOT SENT II III IV VI EMCOR LLC".split())


def mask(s):
    blank = lambda m: re.sub(r"[^\n]", " ", m[0])
    for rx in (r"(?s)```.*?```", r"`[^`\n]*`", r"https?://[^\s)|>\]]+"):
        s = re.sub(rx, blank, s)
    return s


def spelled(abbr, text):
    """text 中是否有连续词组的首字母拼出 abbr(允许夹 and/of/the 等小词)。"""
    want = re.sub(r"[^A-Z]", "", abbr)
    words = re.findall(r"[A-Za-z]+", re.sub(r"['’]s\b", "", text))
    small = {"and", "of", "the", "for", "in", "from", "or", "to"}
    for i in range(len(words)):
        k, j = 0, i
        while j < len(words) and k < len(want):
            w = words[j]
            if w == abbr:
                break
            if w[0].upper() == want[k]:
                k += 1
            elif w.lower() not in small:
                break
            j += 1
        if k == len(want):
            return True
    return False


# 首字母拼不出来的正式名称
SPECIAL = {"GAN": "GAN Human Resources", "PSI": "PSI Services", "GED": "General Educational Development",
           "ETA": "electrical training ALLIANCE", "HTTP": "HyperText Transfer Protocol",
           "HTML": "HyperText Markup Language", "CSV": "Comma-Separated Values", "EL": "EL = Electrical",
           "CORI": "Criminal Offender Record Information", "NEBF": "National Electrical Benefit Fund"}


def check(path):
    s = mask(open(path, encoding="utf-8").read())
    seen, bad = set(), []
    for m in re.finditer(r"(?<![A-Za-z0-9_])[A-Z][A-Z&]{1,7}(?![A-Za-z0-9_&])", s):
        a = m[0]
        if a in seen or a in SKIP:
            continue
        seen.add(a)
        near = s[max(0, m.start() - 90):m.end() + 160]
        if a in SPECIAL and SPECIAL[a] in near:
            continue
        if spelled(a, s[m.end():m.end() + 160]) or spelled(a, s[max(0, m.start() - 90):m.start()]):
            continue
        ctx = s[max(0, m.start() - 20):m.end() + 25].replace("\n", " ")
        bad.append((s.count("\n", 0, m.start()) + 1, a, ctx))
    return bad


if __name__ == "__main__":
    n = 0
    for p in sys.argv[1:]:
        for ln, a, ctx in check(p):
            n += 1
            print(f"{p}:{ln}: {a} 首次出现未给英文全称 | …{ctx}…")
    print(f"共 {n} 处未展开")
    sys.exit(1 if n else 0)
