# 函数式编程（Functional Programming, FP）：给学过 Scala 的生信分析师

> 写于 2026-12-08。读者：本人（内部文档；Python / R 为日常语言，约 10 年前学过一点 Scala）。
> **实测情况**：§2–§3 的 Python 3.11 与 R 4.5.3（含 purrr）示例已在本机实际运行，文中输出是真实输出；
> **Scala 示例本机没有 Scala 环境，没有运行**（`which scala scala-cli sbt` 均无输出），按 Scala 3 语法写成，仅作对照。
> 流行度数字来自 2026-12 的 TIOBE 页面和 Stack Overflow 2026 调查，口径见 §7。

## 0. 结论先行

1. **函数式编程不是一门语言，是一套写法**：把计算写成“输入→输出”的纯函数、数据不原地修改、用 `map / filter / fold` 代替手写循环。
   你 10 年前在 Scala 里学到的，**核心思想在 Python 和 R 里都能直接用**，不需要为此重新学一门语言。
2. **R 本来就是函数式语言**：函数是一等公民、闭包、惰性求值、修改时复制（copy-on-modify）。你写了十年 R，其实一直在用，
   只是没有被叫作 FP。（`lapply`、`Map`、`Reduce`、purrr、dplyr 管道都是。）
3. **对生信分析最值钱的四件事**：① **纯函数 + 不可变数据**——结果可复现、容易测试；② **用 `map` 表达“对每个样本做同一件事”**——
   并行只需把 `map` 换成并行 `map`；③ **用类型/返回值显式表达失败**（Option / Result），代替静默的 `NaN`、`NA`、`None`；
   ④ **管道式组合小函数**。
4. **不必走极端**：大数组原地修改、I/O、状态机这些场景纯 FP 反而更慢更绕（§6）。务实做法是
   **“核心计算写成纯函数，外面一层做 I/O 和状态”**。
5. **纯 FP 语言在生信里是小众**：Scala 在 TIOBE 排第 37（0.32%）、Haskell 第 41（0.24%）；Scala 的地位主要来自 Spark 等 JVM 数据基础设施（§5、§7）。

## 1. 核心概念（对照你学过的 Scala）

| 概念 | 一句话 | Scala | Python | R |
| :--- | :---: | :---: | :---: | :---: |
| 纯函数 | 同样输入永远同样输出，不改外部状态，不做 I/O | `def f(x) = ...` | 普通函数，自觉不改全局 | 普通函数；R 默认拷贝，天然更纯 |
| 不可变数据 | 不原地改，要改就生成新值 | `val`、`List`、`case class` | `tuple`、`frozenset`、`@dataclass(frozen=True)` | 向量/列表修改时复制 |
| 高阶函数 | 函数当参数或返回值 | `xs.map(f)` | `map(f, xs)`、推导式 | `lapply`、`Map`、`purrr::map` |
| 折叠 | 把序列聚合成一个值 | `foldLeft` | `functools.reduce` | `Reduce` |
| 闭包 | 函数记住创建时的环境 | 匿名函数 | `lambda`、嵌套 `def` | 函数工厂 |
| 偏应用 / 柯里化 | 先给一部分参数 | 多参数列表 | `functools.partial` | `purrr::partial` |
| 代数数据类型 + 模式匹配 | 用“和类型”枚举所有情形，编译/运行时检查 | `sealed trait` + `case class` + `match` | `dataclass` + `match`（3.10+） | 无原生支持，常用 `S4`/`if`/`switch` |
| Option / Either | 用值表达“可能没有/可能失败” | `Option`、`Either` | `None`、自定义 `Ok/Err` | `NA`、`tryCatch`、`purrr::safely` |
| 惰性 | 用到才计算 | `LazyList`、`lazy val` | 生成器、`itertools` | 函数参数惰性求值（promise） |
| for 推导式 / monad | 串联可能失败的步骤 | `for { a <- ...; b <- ... } yield` | 无直接对应 | 无直接对应 |

> 你学 Scala 时最难的大概是 **monad / `flatMap` / `implicit`**。对数据分析者，**只需要“Option 链式调用时遇到失败就短路”这一个直觉**，
> 不需要范畴论；`implicit` 在 Scala 3 里已改为 `given / using`，与本文无关。

## 2. 同一个问题三种写法

任务：对一批序列算 GC 含量，空序列要跳过；再把全部序列的碱基数合计。

### 2.1 Python（已运行）

```python
from functools import reduce, partial
from dataclasses import dataclass

seqs = ["ATGCGC", "GGGGCC", "ATATAT", "NNNN", ""]

def gc(s): return sum(c in "GC" for c in s) / len(s)

# 命令式：嵌套循环 + 累加器 + continue
def gc_loop(seqs):
    out = []
    for s in seqs:
        if len(s) == 0:
            continue
        g = 0
        for c in s:
            if c in "GC":
                g += 1
        out.append(g / len(s))
    return out

# 函数式：filter + map（推导式）
gc_fp = [gc(s) for s in seqs if s]
assert gc_loop(seqs) == gc_fp == list(map(gc, filter(None, seqs)))   # 三种写法结果一致
print("gc", [round(x, 3) for x in gc_fp])
```

输出：`gc [0.667, 1.0, 0.0, 0.0]`

```python
# fold：纯函数合并计数，不修改传入的字典
def add_count(acc, s):
    new = dict(acc)                      # 复制，不原地改
    for c in s:
        new[c] = new.get(c, 0) + 1
    return new
counts = reduce(add_count, seqs, {})
print(dict(sorted(counts.items())))      # {'A': 4, 'C': 4, 'G': 6, 'N': 4, 'T': 4}
assert sum(counts.values()) == sum(len(s) for s in seqs)   # 22 == 22
```

### 2.2 R（已运行）

```r
seqs <- c("ATGCGC", "GGGGCC", "ATATAT", "NNNN", "")
gc <- function(s) sum(strsplit(s, "")[[1]] %in% c("G", "C")) / nchar(s)
nz <- Filter(function(s) nchar(s) > 0, seqs)
vapply(nz, gc, numeric(1), USE.NAMES = FALSE)     # 0.667 1.000 0.000 0.000
Reduce(function(acc, s) acc + nchar(s), seqs, 0L) # 22
```

purrr 写法（已运行，输出相同）：

```r
library(purrr)
nz <- keep(seqs, \(s) nchar(s) > 0)
map_dbl(nz, gc)                                   # 0.667 1.000 0.000 0.000
reduce(seqs, \(acc, s) acc + nchar(s), .init = 0L) # 22
```

### 2.3 Scala 3（**未运行**，仅对照）

```scala
val seqs = List("ATGCGC", "GGGGCC", "ATATAT", "NNNN", "")
def gc(s: String): Double = s.count(c => c == 'G' || c == 'C').toDouble / s.length

val result = seqs.filter(_.nonEmpty).map(gc)
val total  = seqs.foldLeft(0)((acc, s) => acc + s.length)
```

三种语言的骨架完全一样：**`filter → map → fold`**。区别只是语法与默认值（R 的 `vapply` 要求声明返回类型，相当于 Scala 的静态类型）。

## 3. 四个对生信最有用的写法

### 3.1 闭包与偏应用：把“阈值”固定下来（已运行）

```python
def make_gc_cutoff(c): return lambda s: len(s) > 0 and gc(s) >= c    # 闭包捕获 c
hi_gc = make_gc_cutoff(0.6)
[s for s in seqs if hi_gc(s)]            # ['ATGCGC', 'GGGGCC']

def min_len_filter(n, seqs): return [s for s in seqs if len(s) >= n]
at_least_6 = partial(min_len_filter, 6)  # 偏应用
at_least_6(seqs)                         # ['ATGCGC', 'GGGGCC', 'ATATAT']
```

R 的写法几乎相同：`make_cutoff <- function(c) function(s) nchar(s) > 0 && gc(s) >= c`，`Filter(make_cutoff(0.6), seqs)` 输出 `"ATGCGC" "GGGGCC"`；
`purrr::partial(add, y = 5)(1:3)` 输出 `6 7 8`。

**用处**：把 `min_mapq`、`min_depth` 这类“分析口径参数”固定成一个带名字的过滤函数，用在几十个样本上，口径只在一处定义。

### 3.2 用返回值表达失败，代替静默的坏值（已运行）

```python
@dataclass(frozen=True)
class Ok:  value: float
@dataclass(frozen=True)
class Err: reason: str

def safe_gc(s: str):
    if not s:                 return Err("empty")
    if set(s) <= {"N"}:       return Err("all N")
    return Ok(gc(s))

for s in seqs:
    match safe_gc(s):                           # 模式匹配（Python 3.10+）
        case Ok(v):  print(repr(s), "ok", round(v, 3))
        case Err(r): print(repr(s), "err", r)
```

输出：`'ATGCGC' ok 0.667`、`'GGGGCC' ok 1.0`、`'ATATAT' ok 0.0`、`'NNNN' err all N`、`'' err empty`。
`dataclass(frozen=True)` 的对象赋值会报 `FrozenInstanceError`（已验证）——这就是 Python 里的“不可变”。

> **R 里一个实测的陷阱**：`gc("")` 是 `0/0`，**返回 `NaN` 而不是报错**。我用 `purrr::safely(gc)` 包起来，5 个元素的 `error` 全为空——
> `safely` 只抓**抛出的错误**，抓不到静默的 `NaN`。所以 R 里要像上面 Python 那样**显式检查并返回失败**，不能指望 `safely`。
> 这正是 FP 里“用类型表达失败”的价值：静默的 `NaN` / `NA` 进入下游汇总，就是生信里最难查的那类错误。

### 3.3 惰性：处理大文件不把全部读进内存（已运行）

```python
from itertools import islice
def fastq_like(n):
    i = 0
    while True:
        yield f"read{i}"; i += 1
list(islice((x.upper() for x in fastq_like(10**9)), 3))     # ['READ0', 'READ1', 'READ2']
```

无限序列只取前 3 个，没有算其余部分。真实用法：逐条读 FASTQ/BAM、`for rec in pysam.AlignmentFile(...)`，边读边过滤边写出，内存与文件大小无关。

### 3.4 不可变与“修改时复制”（R 已运行）

```r
x <- c(1, 2, 3); f <- function(v) { v[1] <- 99; v }
y <- f(x); x   # 1 2 3     y: 99 2 3   —— 函数内修改不影响外部
```

R 默认就是这样；Python 的 `list`/`dict` 则会被函数原地修改，这是 Python 里最常见的“函数式不纯”隐患（`def f(d): d['x']=1` 会改调用者的字典）。

## 4. R 为什么本来就是函数式

| 事实 | 例子 |
| :--- | :---: |
| 一切操作都是函数调用 | `` `+`(1, 2) `` 就是 `1 + 2`；`x[1]` 是 `` `[`(x, 1) `` |
| 函数是一等值 | `sapply(df, mean)`，`Map(f, a, b)` |
| 闭包 | 函数工厂 `make_cutoff()` |
| 惰性求值 | 参数在用到时才计算（promise），所以 `missing()`、`substitute()` 才可用 |
| 修改时复制 | 函数内改参数不影响外面 |
| 管道 | `\|>`（base 4.1+）、`%>%`；dplyr 的 verb 都是“数据框进、数据框出”的纯函数 |

所以你的 Scala 经历对读 *Advanced R*（Wickham）的 Functional Programming 部分是**直接可迁移**的；不需要再学 Scala。

## 5. 在生信里的落点

| 场景 | FP 对应 | 说明 |
| :--- | :---: | :---: |
| 每样本跑同一流程 | `map` over samples | Python 换成 `multiprocessing.Pool.map`、R 换成 `parallel::mclapply` / `furrr::future_map`，**逻辑不用改**，前提是函数纯（不写共享文件、不依赖全局变量） |
| 流程引擎 | Nextflow 的 channel 与 process 是数据流模型 | Nextflow 是 Groovy 写的 DSL，**不是纯 FP**，但“process 输入→输出、不共享状态”与纯函数同构 |
| 大数据基础设施 | Spark 本身是 Scala 写的 | 生信里用 Spark 的项目多通过 Python/Scala API，是否仍需要 Scala 取决于具体项目，**本文未逐个核实** |
| 数据框处理 | dplyr / pandas 的链式调用 | 每一步“进一个表、出一个表”；pandas 里 `inplace=True` 是反 FP 的写法，应避免 |
| 测试与复现 | 纯函数可以只用输入输出测 | 与 §2 里 `assert gc_loop(...) == gc_fp` 一样：**重构时用旧实现当参照，断言新旧一致** |
| 机器学习框架 | JAX 要求函数无副作用 | 与本文思想一致，但与日常生信分析关系较远 |

## 6. 什么时候不该用

| 情形 | 原因 | 怎么做 |
| :--- | :---: | :---: |
| 对大数组逐元素原地修改（numpy 大矩阵） | 每步复制会成倍增加内存与时间 | 用向量化，必要时原地操作，**把原地修改限制在函数内部** |
| 需要状态的过程（读文件、写数据库、进度条） | I/O 本来就是副作用 | 纯函数算结果，外层负责读写 |
| 递归处理很深的结构 | Python 没有尾递归优化，深度默认约 1000 | 改用循环或 `reduce` |
| 团队不熟悉 | 过度“函数式”的 Python（嵌套 `lambda`、`reduce` 套 `reduce`）比循环更难读 | 简单循环能说清的就用循环；推导式够用就不用 `reduce` |

经验法则：**推导式和 `map/filter` 是日常工具，`reduce` 偶尔用，嵌套的组合子少用。**

## 7. 函数式语言的现状（2026-12）

| 语言 | TIOBE 2026-12 | Stack Overflow 2026：做过大量开发的比例 |
| :--- | :---: | :---: |
| Lisp 系 | 第 34 位，0.36% | 2.6% |
| Scala | 第 37 位，0.32% | 2.2% |
| OCaml | 第 40 位，0.27% | 1.2% |
| Haskell | 第 41 位，0.24% | 2.3% |
| Elixir / Erlang / Clojure / F# | 在“第 51–100 位”列表中，未给评级 | 2.6% / 1.5% / 1.3% / 1.2% |

来源：[TIOBE](https://www.tiobe.com/tiobe-index/)（读到页面原文）、[Stack Overflow 2026](https://survey.stackoverflow.co/2026/technology/data/languages)（读到页面原文，样本 14,099 人）。
**口径提醒**：TIOBE 是搜索引擎命中量，Stack Overflow 是自选问卷；两者都不是生产使用量，只能说明“都是小众”。
作为对照，同一份调查里 Python 58.0%、R 4.5%、Perl 3.8%。

## 8. 给你的学习建议

| 优先级 | 做什么 | 理由 |
| :--- | :---: | :---: |
| 1 | 在日常 R 代码里把 `for` 循环改成 `Map / vapply / purrr::map_*`，并**用 `vapply` 声明返回类型** | 零成本，直接提升可读性与可测性 |
| 2 | 在 Python 里养成“函数不改入参、返回新值”的习惯；对分析口径用 `partial` 或闭包固定 | 防止原地修改引起的跨样本污染 |
| 3 | 失败显式化：不要让 `0/0`、`NA` 静默流进汇总，用 `Ok/Err` 或提前校验 | 见 §3.2，这类错误最难排查 |
| 4 | 读 *Advanced R* 第 2 版的 Functional programming 三章（Functionals、Function factories、Function operators） | 与你的 R 经验完全衔接 |
| 5 | **不需要**为了 FP 重新学 Scala / Haskell | 除非你要读 Spark/Scala 项目源码，或纯粹出于兴趣 |

## 9. 附：速查

| 想做的事 | Python | R（base / purrr） | Scala |
| :--- | :---: | :---: | :---: |
| 对每个元素做 f | `[f(x) for x in xs]` / `map(f, xs)` | `vapply(xs, f, numeric(1))` / `map_dbl(xs, f)` | `xs.map(f)` |
| 过滤 | `[x for x in xs if p(x)]` | `Filter(p, xs)` / `keep(xs, p)` | `xs.filter(p)` |
| 折叠 | `reduce(g, xs, init)` | `Reduce(g, xs, init)` / `reduce(xs, g, .init=)` | `xs.foldLeft(init)(g)` |
| 固定部分参数 | `partial(f, a)` | `purrr::partial(f, a = 1)` | 柯里化 / 匿名函数 |
| 组合函数 | `lambda x: g(f(x))` | `\|>`、`purrr::compose` | `f.andThen(g)` |
| 不可变记录 | `@dataclass(frozen=True)` | 列表（修改时复制） | `case class` |
| 表达失败 | 自定义 `Ok/Err` 或返回 `None` | `purrr::safely`（只抓抛出的错误） | `Option` / `Either` |
