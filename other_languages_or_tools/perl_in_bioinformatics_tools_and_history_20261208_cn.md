# Perl 在生物信息学中的现状与兴衰

> 写于 2026-12-08。§1 是本机实测（附复核命令）；§2–§4 是历史与生态综述，依据是领域通行的公开史实，
> **未逐条查证原始出处**，具体年份精确到"年"，个别标注"约"的为记忆近似值。

## 0. 结论先行

1. **Perl 在生信里已经不是"写新东西的语言"，而是"老工具的胶水层"。** 2026 年新发表的工具几乎没有用 Perl 写的；
   但大量**仍在日常主流程里跑**的工具，它的**命令行入口 / 包装脚本**是 Perl。
2. **我们天天在用 Perl，只是没察觉**：本机 `fastqc`、`hisat2`、`bowtie2`（mag 环境）、`kraken2` 的启动命令本身就是
   Perl 脚本（§1 实测）；nf-core/rnaseq 的 Trim Galore、nf-core/sarek 的 Ensembl VEP 都是 Perl。
3. **对我的实际意义是"会读、会排错"，不是"要学会写"**：Perl 出问题时报的是 `Can't locate XXX.pm in @INC`、
   `Setting locale failed` 这类信息，看懂它们足够；新代码一律 Python/R。
4. **兴衰一句话**：1990s 因"文本处理 + 正则 + CGI"成为人类基因组计划的胶水语言 → 2000s 中期顶峰（BioPerl、Ensembl API）
   → Perl 6 长期难产使社区停滞，同时 Python（NumPy/Biopython/pandas/Jupyter）和 R（Bioconductor）接走了"分析"这一层，
   Snakemake/Nextflow 接走了"流程编排"这一层 → 2015 年后进入维护期。

## 1. 本机实测：哪些在用的工具靠 Perl

复核命令（统计某环境 `bin/` 里 shebang 为 perl 的文件）：

```bash
grep -lIs -m1 '^#!.*perl' /home/gao/.conda/envs/<env>/bin/* | wc -l
head -1 /home/gao/.conda/envs/regular_bioinfo/bin/fastqc     # => #!/usr/bin/env perl
```

截至 2026-12-08，各环境中 Perl 脚本数（含 Perl 自带的 `perldoc`、`cpan` 等约 30 个工具）：

| 环境 | Perl 脚本数 | 其中主要的生信 Perl 组件 |
| :--- | :---: | :---: |
| regular_bioinfo | 187 | AGAT（约 75 个 `agat_*.pl`）、BioPerl `bp_*`、fastqc / hisat2 入口、samtools 附带脚本、vcfutils.pl、Control-FREEC 附带脚本 |
| p42_sv_validation_20261023 | 83 | RepeatMasker 全套、kraken2 入口 |
| mag_biobakery | 59 | bowtie2 / kraken2 入口 |
| trust4 | 52 | `run-trust4`、`trust-*.pl` |
| hla | 50 | T1K（`run-t1k`、`t1k-build.pl`） |
| DE_R45 / qc_env / taxprofiler / majiq | 31–46 | 多为 Perl 本体工具 + samtools 附带脚本、fastqc |

本机 Perl 版本：系统 `/usr/bin/perl` = 5.34.0；conda 环境内 = 5.32.1（regular_bioinfo、mag_biobakery 实测）。

### 1.1 按"Perl 在其中的角色"分三类

| 角色 | 工具（✔ = 本机实测为 Perl） | 说明 |
| :--- | :---: | :---: |
| **A. 整个工具就是 Perl** | AGAT ✔、RepeatMasker ✔、TRUST4 后处理 ✔、T1K 入口 ✔、Trim Galore、Bismark、Ensembl VEP、ANNOVAR、Prokka、MAKER、BRAKER、PASA / EVidenceModeler、Circos、vcftools 的 `vcf-*` 工具集、OrthoMCL | 改参数/排错都在 Perl 层 |
| **B. 计算核心是 C/C++/Java，入口是 Perl 包装** | fastqc ✔（核心 Java）、hisat2 ✔、bowtie2 ✔（mag 环境 2.5.5）、kraken2 ✔、RSEM（`rsem-calculate-expression`）、Trinity（`Trinity` 主控脚本） | 性能与 Perl 无关；但参数解析、调子程序、报错信息来自 Perl |
| **C. 附带的小工具脚本** | samtools 的 `*2sam.pl` / `wgsim_eval.pl` ✔、bcftools `plot-vcfstats` ✔、BLAST+ `update_blastdb.pl` ✔、cd-hit 的 `clstr2txt.pl` 等 | 可有可无，常被替代 |

### 1.2 按我的业务线看

| 业务线 | Perl 出现的位置 | 影响程度 |
| :--- | :---: | :---: |
| RNAseq | FastQC 入口、Trim Galore（nf-core/rnaseq 默认修剪器）、HISAT2 入口、RSEM | 中：天天跑，但几乎不需要碰 |
| WGS / 变异注释 | Ensembl VEP（sarek 注释步骤）、vcftools、ANNOVAR、Control-FREEC 辅助脚本 | **高**：VEP 插件、缓存、`--fork` 等问题都要在 Perl 层排错 |
| 宏基因组 | kraken2 / bowtie2 入口 | 低 |
| 基因组注释 / 重复序列 | AGAT、RepeatMasker、MAKER / BRAKER、Prokka | **高**：这一块 Perl 依然是主力 |
| 免疫组库 / HLA | TRUST4、T1K 的包装脚本 | 低 |
| 单细胞 / 空间 | 基本为零 | 无 |

### 1.3 排错时要认得的 Perl 报错

| 报错 | 根因 | 处理 |
| :--- | :---: | :---: |
| `Can't locate Foo/Bar.pm in @INC` | 缺 Perl 模块；或 `#!/usr/bin/env perl` 解析到了**系统 perl**（环境未激活）而模块装在 conda perl 里 | 用 `conda run -n <env>` 跑；`which perl` 确认；缺模块就 `mamba install perl-foo-bar` |
| `perl: warning: Setting locale failed` | `LANG`/`LC_ALL` 指向系统未生成的 locale | 无害，可 `export LC_ALL=C.UTF-8` 消除 |
| 两个环境的模块互相污染 | 用户 shell 里设置了 `PERL5LIB`，被所有 perl 继承 | `env | grep PERL` 检查，运行前 `unset PERL5LIB` |
| VEP 报 cache / 版本不匹配 | VEP 版本与 cache 版本必须一致（例如 VEP 110 配 cache 110） | 不是 Perl 问题本身，但报错堆栈来自 Perl |

## 2. Perl 语言本身的兴衰

| 时期 | 事件 | 意义 |
| :--- | :---: | :---: |
| 1987 | Larry Wall 发布 Perl 1.0 | 定位：比 awk/sed 强、比 C 快写的"报表与文本处理语言" |
| 1994 | Perl 5 | 引入模块、引用、面向对象 → 可写大型程序；CPAN（1995）成为最早的大型语言包仓库 |
| 1995–2003 | Web 早期 CGI 的事实标准 | "互联网的胶带"（duct tape of the Internet）；LAMP 中的 P 最早就指 Perl |
| 2000 | 宣布 Perl 6 | 不向后兼容的重新设计，**开发持续约 15 年**（2015 年才正式发布） |
| 2000s 中后期 | 社区注意力被 Perl 6 分散，Perl 5 被视为"将被取代" | 新项目转向 Python、Ruby、PHP；招聘与教学逐步流失 |
| 2019 | Perl 6 改名 **Raku** | 正式承认它是另一门语言，Perl 5 继续独立演进 |
| 2020 | 宣布 Perl 7（Perl 5 + 现代默认值），之后搁置 | 反映社区对"打破兼容"的强烈分歧 |
| 2020s | Perl 5 仍按年发布（5.36、5.38、5.40…） | 稳定、保守，主要服务存量系统 |

**为什么衰落（语言层面）**

- **"写时容易、读时困难"**：TMTOWTDI（There's More Than One Way To Do It）哲学 + 大量隐式变量（`$_`、`@_`）+ 符号（sigil）
  使代码风格高度个人化，**团队协作与多年维护成本高**；Python 的"只有一种显然的写法"恰好相反。
- **Perl 6 的 15 年空窗**：最致命的不是 Perl 6 本身，而是它让 Perl 5 在关键的 2000s 显得"即将过时"，社区和资金都在观望。
- **数值计算生态缺席**：PDL 远不如 NumPy/SciPy 普及；没有对应 Jupyter、pandas、scikit-learn 的东西。
- **面向对象是后加的**（bless 哈希），Moose/Moo 只是补救，不是语言内建。

## 3. Perl 在生物信息学中的兴衰

### 3.1 兴起（1990s–2005）：为什么当年是 Perl

- **生信早期的核心工作是文本处理**：FASTA/GenBank/EMBL 记录解析、BLAST 输出解析、格式转换、拼接各个 C 程序 —— 正是 Perl 的
  正则 + 哈希 + 一行流的强项。
- **1996 年 Lincoln Stein 的文章 "How Perl Saved the Human Genome Project"**：描述各基因组中心之间格式不统一、靠 Perl 互相转换
  拼起流水线。这篇文章本身就成为"Perl = 生信语言"的标志。
- **BioPerl**（1990s 中期起步，2002 年发表于 *Genome Research*）：第一个大型开源生信工具库，`Bio::SeqIO`、`Bio::SearchIO`
  定义了此后 Biopython 等库的 API 模式。
- **Ensembl Perl API**（1999 年起）：Ensembl 的数据库访问层与网站均以 Perl 构建；VEP 由此而来。
- **UCSC、NCBI 周边、GMOD（GBrowse、Chado 工具）** 大量使用 Perl；当年的生信培训课程（如 *Beginning Perl for Bioinformatics*，
  O'Reilly 2001）把 Perl 作为入门语言。

### 3.2 顶峰（约 2003–2010）

- NGS 刚兴起时，第一代 NGS 工具的"外壳"大多是 Perl：比对器的包装脚本、格式转换脚本、组装与注释流水线（MAKER、
  Trinity 主控、RSEM、Bismark、RepeatMasker、Circos…）。
- 这些工具今天仍在用，所以 §1 的 Perl 存量**几乎全部来自这一时期**。

### 3.3 衰落（约 2010 至今）：被三股力量分层接走

| 被接走的层 | 接手者 | 关键原因 |
| :--- | :---: | :---: |
| **统计分析** | R / Bioconductor（2001 起） | DESeq2、edgeR、limma 等统计方法只在 R 里有；Perl 从未进入这一层 |
| ~~**通用分析与新工具开发**~~ | ~~Python（Biopython 2000 起；NumPy/pandas/Jupyter；后来 scanpy、深度学习）~~ | ~~可读性好、数值生态完整、教学首选；机器学习时代彻底拉开差距~~ |
| **日常分析（2010s）**（更正） | **R + Bash**：R 做下游统计与作图，Bash 串上游流程与集群作业 | 用户亲历：2016 年起职业工作与同行交流中 R 绝对主导、Bash 工作量与 R 相当（见[反思文档](python_mainstream_claim_2015_reflection_20261208_cn.md)） |
| **新工具开发与机器学习**（更正） | Python 逐步上升；2018 年 scanpy、深度学习之后明显扩大 | 在开发者与 CS / ML 背景人群中先上升，进入分析者的日常主力要晚得多 |
| **流程编排（胶水）** | Snakemake（2012）、Nextflow（2013）、WDL/CWL；nf-core（2018） | 这本来是 Perl 最核心的地盘；专用工作流引擎提供了断点续跑、容器、集群调度，手写 Perl 胶水失去存在理由 |
| **高性能核心** | C/C++、Rust、Java | Perl 从来不负责这一层，没有变化 |

**一手时间点（用户亲历，2026-12-08 补充）**：2013 年工作中 Perl、R、Bash 并用，Perl 用得最多；2016 年成为职业分析师时，
R 已是下游绝对主流，Perl 基本消失，很多分析师开始尝试 Python。⇒ 在日常分析层面，Perl 的退出集中发生在 **2013–2016 年**，
比上表"约 2010 至今"的笼统说法更晚、更快。详见[反思文档 §2.0](python_mainstream_claim_2015_reflection_20261208_cn.md)。

另外两个推力：

- **容器化与包管理**：Bioconda/Docker 让"装一个 Python 工具"变得简单，而 Perl 的 XS 模块编译、`@INC` 路径问题反而成了
  安装痛点（§1.3 那些报错正是这一痛点的现状）。
- **继任工具的直接替换**：Prokka（Perl）→ Bakta（Python）；OrthoMCL（Perl）→ OrthoFinder（Python）；
  Trim Galore（Perl 包装 cutadapt）→ fastp（C++）；ANNOVAR 的部分场景 → VEP/snpEff；
  BioPerl → Biopython / pysam / pyfaidx。BioPerl 本身已多年处于低活跃维护状态。

### 3.4 仍未被取代的地盘

- **Ensembl VEP**：变异注释的主流工具之一，至今是 Perl，且 Ensembl 没有用其他语言重写的迹象。
- **基因组注释生态**（MAKER / BRAKER / PASA / EVM / RepeatMasker / AGAT）：工具链深、维护者稳定、替换成本高。
- **命令行一行流**：`perl -ne`、`perl -pe 's/.../.../'` 在处理 FASTA/GTF 时仍比 awk 更顺手，很多老手仍在用。
- **存量 Perl 包装脚本**：只要 bowtie2/hisat2/kraken2/fastqc 的入口不改写，Perl 就会一直装在每个环境里
  （某个工具的入口是不是 Perl，以本机 `head -1 $(which <工具>)` 为准，不同版本可能不同）。

## 4. 对我工作的建议

| 情景 | 建议 |
| :--- | :---: |
| 写新脚本 / 新分析 | 不用 Perl；Python 为主，统计用 R |
| 碰到 Perl 工具报错 | 先 `which perl` + `head -1 <工具>` 确认用的是哪个 perl，再看 §1.3 表 |
| 要改 VEP / AGAT / RepeatMasker 行为 | 优先查命令行参数与插件；确需改源码时只读懂相关子程序，不重写 |
| 一行流文本处理 | 可以用 `perl -ne`，但写进 step 脚本时改成 Python 或 awk，保证别人能读 |
| 评估是否学 Perl | 只需"阅读级"：标量/数组/哈希三种 sigil、`$_`、正则、`use`/`@INC`；约半天 |
