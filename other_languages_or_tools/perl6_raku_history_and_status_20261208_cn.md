# Perl 6（Raku）的历史与现状

> 写于 2026-12-08。本机未安装 Raku（`which raku rakudo perl6 zef` 均无输出，conda 环境内也没有），
> 因此本文没有实测部分，全部为依据公开史实的综述；年份可信，**个别细节（标"约"处）为记忆近似值，未逐条查证原始出处**。
> 姊妹文档：[perl_in_bioinformatics_tools_and_history_20261208_cn.md](perl_in_bioinformatics_tools_and_history_20261208_cn.md) §2。

## 0. 结论先行

1. **Perl 6 不是 Perl 5 的升级版，而是另一门语言**：2000 年宣布、2015 年圣诞节才发布第一个正式语言版本（6.c），
   2019 年正式改名 **Raku**，与 Perl 5 彻底分家。
2. **它在技术上相当先进**（grammar 内建、渐进类型、默认有理数、Unicode 字素级字符串、内建并发），但**来得太晚**：
   15 年开发期间，Python、Ruby、JavaScript 已经占据了它想去的位置。
3. **现状 = 小而活跃的社区语言**：Rakudo 编译器保持定期发布、语言版本 6.e 仍在推进，但用户规模很小，几乎没有工业或
   科研生产使用；**在生物信息学中可以视为不存在**。
4. **它对 Perl 的最大影响是反向的**：漫长的"Perl 6 即将取代 Perl 5"预期让 Perl 5 在 2000s 被视为过时，
   是 Perl 整体衰落的主要原因之一。
5. **当年学 Perl 5 时见到的"Perl 6 前瞻语法"多数没有留下来**：从 Perl 6 借进 Perl 5 的智能匹配 `~~` 与 `given/when`
   经历了"实验 → 宣布失败、计划移除 → 改为保留但默认关闭"的反复（§5，已对照官方 perldelta 核实）。Perl 5 核心知识则全部仍有用。

## 1. 时间线

| 年份 | 事件 | 意义 |
| :--- | :---: | :---: |
| 2000 | Larry Wall 在 Perl Conference 宣布 Perl 6 | 起因是社区对 Perl 5 内部代码难以演进的不满；目标是"一次修掉所有历史包袱"，不保证向后兼容 |
| 2000–2001 | 社区提交 361 份 RFC | 需求收集阶段，诉求庞杂且相互冲突 |
| 2001–2004 | Larry Wall 发表 Apocalypses，Damian Conway 发表 Exegeses；后整理为 Synopses（设计规范） | 设计以文档形式推进，长期没有可运行的实现 |
| 2001 起 | Parrot 虚拟机项目 | 目标是成为 Perl 6 及多种动态语言的通用 VM；进展缓慢，最终未成为 Perl 6 主平台 |
| 2005 | Audrey Tang 用 Haskell 写出 **Pugs** | 第一个能实际运行大部分 Perl 6 代码的实现；更重要的遗产是**官方测试集**（roast），此后"语言 = 能通过这套测试的实现" |
| 约 2008 | **Rakudo** 编译器（最初运行于 Parrot）成为主线实现 | 引入 NQP（Not Quite Perl）自举层 |
| 2010 | 首个 **Rakudo Star** 发行版 | 面向"早期使用者"的可用打包，但性能与完整性仍不足 |
| 约 2012 | **MoarVM** 虚拟机启动，随后成为 Rakudo 主后端；也有 JVM 后端 | 对象模型 6model（Jonathan Worthington）成为核心 |
| 约 2014 | Rakudo 停止支持 Parrot | Parrot 项目随后淡出 |
| **2015-12-25** | 语言版本 **6.c**（"Christmas"）发布 | 第一个稳定语言规范；呼应多年的玩笑"Perl 6 会在圣诞节发布——只是没说哪年" |
| 2018 | 语言版本 **6.d**（"Diwali"） | 增量改进 |
| **2019** | 正式改名 **Raku** | Elizabeth Mattijsen 发起，Larry Wall 同意；承认它与 Perl 5 是两门语言，结束"Perl 6 取代 Perl 5"的误解 |
| 2020 | Perl 5 社区宣布 Perl 7 后搁置 | 与 Raku 无关，但"7"这个号码本身就是为了跳过"6" |
| 2020s | Rakudo 按月或按季度发布；**RakuAST** 重写项目推进；6.e 以预览形式提供 | RakuAST 是宏（macro）与 6.e 的基础 |

## 2. 语言特性（为什么技术上值得一看）

| 特性 | 说明 | 与 Python / Perl 5 的对比 |
| :--- | :---: | :---: |
| **Grammar 内建** | 可以把正则组合成完整语法（`grammar … { token … rule … }`），直接写解析器 | Python 需 lark/pyparsing；Perl 5 只有正则。这是 Raku 公认最强项 |
| **渐进类型** | 变量可不写类型，也可写 `Int`、`Str`、自定义 subset 类型，并在多重分派中使用 | 类似 Python 类型注解，但运行时真正检查 |
| **默认有理数** | `0.1 + 0.2 == 0.3` 为 True（字面量是 `Rat`） | Python 与 Perl 5 都是浮点，结果为 False |
| **字素级 Unicode** | `.chars` 按用户感知字符计数（NFG），emoji + 修饰符算 1 个 | Python 按码点计数 |
| **惰性列表** | `(1..Inf).grep(*.is-prime)[^10]` | 类似 Python 生成器，但语法内建 |
| **Junctions** | `if $x == 1 | 2 | 3` | 语法糖级别的"任一/全部" |
| **Hyper / race 操作** | `.hyper.map(...)` 自动并行；`>>+<<` 元操作符 | 内建数据并行 |
| **并发原语** | Promise、Supply（反应式流）、Channel | 比 Perl 5 线程模型现代得多 |
| **完整对象系统** | class / role（类似 trait）/ 元对象协议（MOP） | Perl 5 的 OO 是 `bless` 后加的 |
| **sigil 不变** | `@array[0]` 而非 Perl 5 的 `$array[0]` | 修掉了 Perl 5 最让初学者困惑的规则 |
| **Inline::Perl5** | 可直接调用 CPAN 的 Perl 5 模块 | 弥补生态不足的主要手段 |

## 3. 现状（截至写作时的总体判断）

| 维度 | 现状 |
| :--- | :---: |
| 实现 | Rakudo on MoarVM 是唯一主流实现；JVM 后端维护程度较低 |
| 包管理 | `zef`；模块目录 raku.land；模块数量为数千量级，远小于 CPAN（Perl 5）或 PyPI |
| 性能 | 启动慢、许多操作比 Perl 5 / Python 慢；多年持续优化，但仍不是选它的理由 |
| 工具链 | IDE 支持有限（曾有 Comma IDE，后停止商业开发）；有语言服务器与编辑器插件 |
| 社区 | 规模小但持续活跃：每年 Raku Advent Calendar、Raku Conference、IRC/Discord |
| 使用场景 | 个人脚本、文本解析、语言实验、教学；**几乎没有公开的大规模生产用例** |
| 生物信息学 | 早期有 BioPerl6 尝试，未形成生态；没有任何主流生信工具用 Raku 编写 |

## 4. 为什么失败（作为"第二系统"的教训）

1. **第二系统效应**（Brooks《人月神话》）：第一个成功系统的作者在第二个系统里试图实现所有被搁置的想法，导致设计过大、
   交付无期。Perl 6 是这一效应的教科书案例。
2. **先写规范、后写实现**：前 5 年几乎只有设计文档；直到 Pugs 出现才有真正的反馈回路。
3. **虚拟机押错**：Parrot 试图同时服务多种语言，最终两头落空，Rakudo 不得不迁到 MoarVM。
4. **命名造成的伤害**：叫"Perl 6"让外界以为 Perl 5 会被取代，于是新项目既不选 Perl 5（"要过时了"）也选不了 Perl 6
   （"还没发布"）。2019 年改名本质上是对这一错误的修正，但已晚了近 20 年。
5. **时间窗口**：2000–2015 年间正是 Python（科学计算、数据分析、机器学习）、Ruby（Rails）、JavaScript（Node.js）崛起期，
   Perl 原本的"文本处理 + 胶水 + Web"地盘被全部分走。

## 5. Perl 5 学习者见过的"Perl 6 语法"，后来怎样了

> 本节针对一个具体经历：2000s–2010s 学 Perl 5 时，会不断读到"Perl 6 的新语法"或"从 Perl 6 移植来的特性"，
> 它们变化大、互不兼容，直到 Perl 6 发布也很难理清。**这种混乱是结构性的，不是学习方法的问题**：
> 那十几年里 Perl 5 与 Perl 6 的边界本身一直在移动。

### 5.1 三个来源与各自的结局

| 来源 | 当时见到的语法 | 结局 |
| :--- | :---: | :---: |
| **Perl 5.10（2007）通过 `use feature` 移植回来的特性** | `say`、`state`、`//`（defined-or） | **留下来了**，至今稳定可用 |
| 同上 | `given/when`（`switch` feature）、智能匹配 `~~`（smartmatch） | 实验特性 → 5.38 宣布"实验失败"并计划在 5.42 移除 → **5.42 又改为保留**，但默认关闭（见 §5.2） |
| **CPAN 上的 `Perl6::*` 仿真模块** | `Perl6::Say`、`Perl6::Junction`、`Perl6::Form`、`Perl6::Slurp` 等 | 社区作者按当时的设计文档写的仿真，**不代表 Perl 6 最终的样子**；如今基本无人维护 |
| **Apocalypse / Synopsis 设计文档、Pugs 时期示例代码与书籍** | sigil 不变（`@array[0]`）、`.` 做方法调用、`~` 做字符串连接、junction、grammar | 设计反复修改多轮；2015 年 6.c 与早期文档有不少出入，按旧文档写的代码在 Rakudo 上常常不能运行 |

### 5.2 智能匹配与 given/when 的反复（官方 perldelta 核实）

| Perl 版本 | 状态 | 官方原文要点 |
| :--- | :---: | :---: |
| 5.10.0（2007） | 引入，从 Perl 6 设计借来 | — |
| 5.18（2013） | 重新标为 experimental，使用即警告 | 规则过于复杂、难以预测 |
| **5.38（2023）** | **deprecated** | "we are declaring the experiment a failure"；"These features will be entirely removed from perl in v5.42.0" |
| **5.42（2025）** | **未移除，改为放在 feature 开关后** | "After extensive discussion their removal has been indefinitely postponed" |

5.42 之后的具体规则：

- 智能匹配需要 `smartmatch` feature：在 5.40 及以前的 feature bundle 中默认开启，**5.41 及以后的 bundle（含 `use v5.42`）中关闭**，
  可用 `use feature "smartmatch";` 单独打开。
- `given/when` 需要 `switch` feature：在 v5.9.5–v5.34 的 bundle 中默认开启，**5.35 及以后关闭**，可用 `use feature "switch";` 单独打开。

来源：[perl5380delta](https://perldoc.perl.org/perl5380delta)、[perl5420delta](https://perldoc.perl.org/perl5420delta)（2026-12-08 查阅）。

**对本机的实际影响**：本机系统 perl 为 5.34.0、conda 环境内为 5.32.1，都早于 5.38 ⇒ 老代码里的 `given/when`、`~~`
仍可运行（只出 experimental 警告）。将来若环境升级到 5.42 且脚本写了 `use v5.42`，这些语法会直接报错，需要显式打开对应 feature。

### 5.3 当年学的哪些仍然有价值

| 学过的内容 | 今天的价值 |
| :--- | :---: |
| Perl 5 核心：正则、哈希、引用、上下文、一行流、CPAN 模块用法 | **全部仍有用**：读 VEP、Bismark、RepeatMasker、AGAT、Trim Galore 源码与报错靠的就是它（见姊妹文档 §1） |
| 正则思维、哈希驱动的数据处理习惯 | 直接迁移到 Python（`re`、`dict`）和 awk |
| `say` / `state` / `//` | 仍是 Perl 5 的正式语法 |
| `given/when`、`~~` | 只需能读懂老代码；新代码不要用 |
| `Perl6::*` 模块与早期 Perl 6 设计文档里的语法 | 没有实际用途；它们追的是一个从未稳定过的目标 |

## 6. 对我的意义

| 问题 | 判断 |
| :--- | :---: |
| 需要学 Raku 吗 | 不需要：生信与数据分析生态中没有它的位置 |
| 会在工作中碰到吗 | 几乎不会；碰到的"Perl"都是 Perl 5（见姊妹文档 §1） |
| 有什么值得借鉴 | Grammar 思路适合写复杂格式解析器（在 Python 中可用 lark 实现同样思路）；默认有理数提醒浮点比较的陷阱 |
| 看到 "Perl 6" 字样怎么理解 | 等同 Raku，与 `/usr/bin/perl`（Perl 5）无关；两者不能互相运行代码 |
