# Java 在生物信息学中的应用

> 写于 2026-12-08。§1 为本机实测（附复核命令）；§2–§5 为依据公开文献的综述，**未逐条查证原始出处**，年份可信，标"约"处为近似值。
> 同系列：[C/C++](c_cpp_in_bioinformatics_20261208_cn.md) · [Perl](perl_in_bioinformatics_tools_and_history_20261208_cn.md) ·
> [Rust](rust_in_bioinformatics_20261208_cn.md) · [Perl 6 / Raku](perl6_raku_history_and_status_20261208_cn.md)

## 0. 结论先行

1. **Java 在生信中占据三块明确的地盘**：
   ① **Broad Institute 生态**（GATK、Picard、htsjdk）—— 变异检测的行业标准；
   ② **跨平台图形界面**（IGV、Cytoscape、Jalview、FastQC 的 GUI、ImageJ/Fiji）；
   ③ **流程引擎**（Nextflow 跑在 JVM 上，用 Groovy 写；Cromwell/WDL 用 Scala）。
2. **我们天天在用 JVM**：nf-core 的每一次运行都是一个 Java 进程；sarek 的 GATK 步骤、FastQC 的核心计算都是 Java。
3. **Java 工具的问题几乎都是 JVM 问题**：堆内存（`-Xmx`）、临时目录、GC 线程数、Java 版本 —— 与工具本身的算法无关。
   本机 6 个环境装着 **4 个不同主版本的 Java（11 / 17 / 21 / 23）**（§1.2），是版本问题的潜在来源。
4. **Java 在生信里不再扩张**：新工具很少用 Java 写；性能敏感的部分在被 C++/CUDA（如 NVIDIA Parabricks、DRAGEN）和 Rust 取代，
   但 GATK、IGV、Nextflow 的地位短期内不会动摇。

## 1. 本机实测

复核命令：

```bash
grep -lsE '(^|[ "/])java( |"|$)|-jar |\.jar' /home/gao/.conda/envs/<env>/bin/*   # 调用 java 的包装脚本
/home/gao/.conda/envs/<env>/bin/java -version
```

### 1.1 Java 工具（截至 2026-12-08）

| 工具 | 所在环境 | 版本 / 位置 | 用途 |
| :--- | :---: | :---: | :---: |
| GATK（含 Picard 工具集） | regular_bioinfo | 4.6.2.0（`share/gatk4-4.6.2.0-1/`）；入口 `gatk` 是 Python 包装 | 变异检测、BAM 预处理 |
| GRIDSS / VIRUSBreakend | p42_sv_validation_20261023 | 2.13.2（`share/gridss-2.13.2-6/`），约 40 个 Java 子命令包装 | 结构变异检测、病毒整合 |
| FastQC | DE_R45、qc_env、regular_bioinfo | 入口为 Perl 脚本，核心为 Java | 测序质控 |
| IGV | igv_snap | `igv`、`igv_hidpi` | 基因组浏览器 |
| Nextflow | base（miniforge3）、mag_biobakery、qc_env、regular_bioinfo、taxprofiler | base 为 25.10.4 | 流程引擎（JVM + Groovy） |
| nf-test | taxprofiler | 0.9.5 | Nextflow 流程测试框架 |

### 1.2 各环境的 Java 版本

| 环境 | Java 版本 |
| :--- | :---: |
| DE_R45 | OpenJDK 11.0.1 |
| taxprofiler | OpenJDK 17.0.18 |
| igv_snap | OpenJDK 21.0.10 |
| mag_biobakery、p42_sv_validation_20261023、qc_env、regular_bioinfo、base | OpenJDK 23.0.2 |

⇒ **同一个工具在不同环境中可能跑在不同 Java 上**（如 FastQC 在 DE_R45 用 Java 11，在 regular_bioinfo 用 Java 23）。
新版 GATK、Nextflow 对最低 Java 版本有要求（具体最低版本以各工具当前文档为准），在 Java 11 环境中可能无法启动。

## 2. 历史

| 时期 | 事件 | 意义 |
| :--- | :---: | :---: |
| 1995 | Java 发布（Sun Microsystems），"一次编写，到处运行" | 跨平台 GUI 与企业软件的主力 |
| 1999 起 | BioJava | 对应 BioPerl 的 Java 生信库，影响力远小于 BioPerl / Biopython |
| 2002 | Cytoscape | 分子互作网络可视化，至今仍是标准工具 |
| 约 2004 | Jalview | 多序列比对可视化 |
| 2009 起 | **Picard** 与 **htsjdk** | Broad 的 BAM 处理工具集，htsjdk 是 htslib 的 Java 对应物 |
| 2010 | **GATK** 发表（McKenna et al., *Genome Research*） | 变异检测的行业"最佳实践"（Best Practices）由此建立 |
| 2010 | FastQC（Babraham） | 测序质控事实标准 |
| 2011 | **IGV** 发表 | 桌面基因组浏览器标准 |
| 2012 | snpEff / SnpSift | 变异功能注释（VEP 的 Java 对应） |
| 2013 | **Nextflow** | JVM 上的流程引擎；2018 年 nf-core 社区成立 |
| 2014 | Trimmomatic | 接头 / 质量修剪（后来大多被 fastp、cutadapt 替代） |
| 约 2015 | Cromwell（Scala）+ WDL | Broad 的流程引擎，Terra 平台使用 |
| 2017 | **GATK4** | 重写，Apache Spark 支持，Picard 并入；入口改为 Python 包装 `gatk` |
| 2020s | DRAGEN-GATK、NVIDIA Parabricks（GPU，C++/CUDA） | 性能关键路径从 Java 转向硬件加速 |

其他常见 Java 工具：Qualimap（比对质控）、Pilon（组装纠错）、BEAGLE（单倍型定相 / 基因型填补）、MiXCR（免疫组库）、
Trinity 的 Butterfly 组件、ImageJ / Fiji（成像）。

## 3. 为什么是 Java

| 优势 | 说明 |
| :--- | :---: |
| 跨平台 GUI | Swing / JavaFX 让 IGV、Cytoscape、FastQC 在 Windows / macOS / Linux 上同一份程序可用 —— 这对湿实验用户最重要 |
| 大型团队工程 | 静态类型、成熟 IDE 与测试工具，适合 Broad 这种有专职软件工程师的机构 |
| JIT 性能 | 长时间运行的任务中，JIT 编译后性能接近 C++ 的一半到同级，远快于 Perl / Python |
| 无段错误 | 有边界检查与垃圾回收，异常输入时抛异常而不是静默写坏内存 |
| 生态 | Spark、Hadoop 等大数据框架都在 JVM 上，GATK4 借此做分布式 |

| 劣势 | 说明 |
| :--- | :---: |
| 内存占用大 | JVM 自身开销 + 对象头开销，处理同样数据通常比 C 多用几倍内存 |
| 启动慢 | JVM 启动与类加载约数秒，对"大量小任务"不友好（Nextflow 本身启动就需数秒） |
| 运行时依赖 | 必须有合适版本的 JVM；版本错配是常见故障源 |
| 科学计算生态弱 | 没有 numpy / R 级别的数值与统计生态，分析层从未进入 |

## 4. 实用陷阱：Java 工具的 JVM 问题

| 现象 | 原因 | 处理 |
| :--- | :---: | :---: |
| `java.lang.OutOfMemoryError: Java heap space` | 堆上限（`-Xmx`）太小 | GATK：`gatk --java-options "-Xmx16g" ...`；Picard 同理 |
| 进程被系统或容器杀掉（exit 137），无 Java 报错 | `-Xmx` 设得接近或超过容器 / 进程内存上限；JVM 堆外内存（native、线程栈）未计入 | `-Xmx` 设为分配内存的约 75–85%；Nextflow 进程 `memory` 要留余量 |
| 实际 CPU 占用远超设定线程数 | JVM 的 GC 与 JIT 编译线程默认按机器核数创建 | 加 `-XX:ParallelGCThreads=2` 等；按 CLAUDE.md 56 线程上限计算时把 JVM 开销算进去 |
| `/tmp` 被写满 | Java 默认临时目录是 `/tmp`（GATK 排序、Picard MarkDuplicates 写大量临时文件） | `--tmp-dir` 或 `-Djava.io.tmpdir=/大盘路径` |
| `UnsupportedClassVersionError` | 工具用新版 Java 编译，运行时 Java 太旧 | 检查 `which java` 与 `java -version`；本机 DE_R45 的 Java 11 最可能触发 |
| Nextflow 报 Java 版本不符 | Nextflow 新版本对 JVM 有最低要求 | 用 `NXF_JAVA_HOME` 指定合适 JVM，或在对应环境中运行 |
| FastQC 多线程内存不够 | FastQC 每线程固定分配内存 | 线程数 × 每线程内存 ≤ 分配上限；新版 FastQC 有 `--memory` 参数 |

## 5. 对我的意义

| 问题 | 判断 |
| :--- | :---: |
| 当年学 Java 有用吗 | 有用：堆、GC、classpath、JVM 参数、异常栈的知识，正是排查 GATK / Nextflow / IGV 问题所需 |
| 需要再写 Java 吗 | 不需要；Nextflow 流程里写的是 Groovy 风格的 DSL，Java 背景让它更好读 |
| 最常用的 Java 知识 | `-Xmx` 与容器内存的关系、`java.io.tmpdir`、GC 线程数、读懂 Java 异常栈（看 `Caused by:` 最后一段） |
