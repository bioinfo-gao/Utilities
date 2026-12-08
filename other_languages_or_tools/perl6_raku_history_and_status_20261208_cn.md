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

## 5. 对我的意义

| 问题 | 判断 |
| :--- | :---: |
| 需要学 Raku 吗 | 不需要：生信与数据分析生态中没有它的位置 |
| 会在工作中碰到吗 | 几乎不会；碰到的"Perl"都是 Perl 5（见姊妹文档 §1） |
| 有什么值得借鉴 | Grammar 思路适合写复杂格式解析器（在 Python 中可用 lark 实现同样思路）；默认有理数提醒浮点比较的陷阱 |
| 看到 "Perl 6" 字样怎么理解 | 等同 Raku，与 `/usr/bin/perl`（Perl 5）无关；两者不能互相运行代码 |
