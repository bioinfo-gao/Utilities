# C（及 C++）在生物信息学中的应用

> 写于 2026-12-08。§1 为本机实测（附复核命令）；§2–§5 为依据公开文献的综述，**未逐条查证原始出处**，年份可信。
> 同系列：[Perl](perl_in_bioinformatics_tools_and_history_20261208_cn.md) ·
> [Java](java_in_bioinformatics_20261208_cn.md) · [Rust](rust_in_bioinformatics_20261208_cn.md) ·
> [Perl 6 / Raku](perl6_raku_history_and_status_20261208_cn.md)

## 0. 结论先行

1. **C/C++ 是生信的"计算核心层"，三十年没有被替代过**：比对（bwa、minimap2、STAR、bowtie2）、格式处理（samtools、
   htslib、bcftools）、定量（featureCounts、salmon 1.x）、序列搜索（BLAST、HMMER、DIAMOND）几乎全部是 C 或 C++。
2. **纯 C 与 C++ 是两种风格**：Heng Li（bwa、samtools、minimap2、seqtk）与 HMMER、Subread 走纯 C 路线，小而快、依赖少；
   STAR、bowtie2、fastp、DIAMOND、SPAdes、bedtools、BLAST+ 走 C++ 路线（本机实测，§1）。
3. **我们在 Python / R 里也一直在用 C**：pysam 封装 htslib、numpy/scipy 的底层、R 的 Rcpp / Rhtslib —— 上层语言只是外壳。
4. **新工具正在从 C/C++ 转向 Rust**（见 Rust 文档），但 **htslib 作为全行业的格式基础设施仍是 C**，短期内不会变。
5. **当年学 C 的价值在于排错**：理解指针、内存、线程、静态 / 动态链接，才能解释"为什么这个工具吃 30 GB 内存""为什么
   `-@ 8` 实际占了 9 个线程""为什么换台机器就 `Illegal instruction`"。

## 1. 本机实测

### 1.1 判定方法

- C++ 判据：二进制中含 C++ 运行时符号（`__cxa_throw`、`_ZNSt`、`GLIBCXX`）。**不能只看动态链接的 `libstdc++`**：
  STAR、BLAST+ 等是静态链接的 C++，`readelf -d` 看不到 `libstdc++`，只看动态库会被误判为 C。
- 复核命令：

```bash
f=$(readlink -f /home/gao/.conda/envs/regular_bioinfo/bin/STAR)
strings -a $f | grep -cE '__cxa_throw|_ZNSt|GLIBCXX'   # >0 ⇒ C++；=0 且非 Rust/Go ⇒ C
readelf -d $f | grep NEEDED                            # 看动态依赖（如 libhts.so）
```

### 1.2 结果（截至 2026-12-08，`/home/gao/.conda/envs/*/bin/`）

| 工具 | 语言 | C++ 符号数 | 说明 |
| :--- | :---: | :---: | :---: |
| samtools、bcftools | C | 0 | 动态链接 `libhts.so`（htslib） |
| htsfile、tabix、bgzip | C | 0 | htslib 自带工具 |
| bwa、minimap2、seqtk | C | 0 | Heng Li 的纯 C 工具 |
| featureCounts、subread-align | C | 0 | Subread 包 |
| hmmsearch 等 HMMER 工具、`esl-*` | C | 0 | HMMER 与其底层库 Easel |
| FastTree、raxmlHPC | C | 0 | 系统发育树；raxml 有 SSE3 / AVX2 / PTHREADS 多个编译变体 |
| mosdepth | Nim（编译为 C） | 0 | 被判为 C 是因为 Nim 先转译成 C 再编译 |
| STAR | C++ | 2274 | 静态链接 |
| bowtie2-align-s、hisat2-align-s | C++ | 9106 / 1735 | 入口是 Perl 包装（见 Perl 文档） |
| fastp | C++ | 3911 | |
| DIAMOND | C++ | 12620 | 蛋白比对（BLAST 加速替代） |
| salmon 1.10.3（DE_R45） | C++ | 2678 | 注意 splicing 环境的 salmon 2.7.0 是 Rust（见 Rust 文档） |
| bedtools | C++ | 477 | |
| delly | C++ | 626 | 动态链接 `libhts.so` |
| spades-core | C++ | 119 | 入口是 Python |
| blastn 等 BLAST+ | C++ | 18 | NCBI C++ Toolkit，静态链接 |

全部 conda 环境中的 ELF 可执行文件粗分（含非生信系统工具，按动态库 + Rust/Go 特征判定，C++ 会被低估）：
C 1883、C++ 282、Go 13、Rust 8。

## 2. 历史

| 时期 | 代表工具 | 语言 | 意义 |
| :--- | :---: | :---: | :---: |
| 1980s | FASTA（Pearson & Lipman） | C | 第一批启发式序列数据库搜索 |
| 1990 | BLAST | C（NCBI C Toolkit）→ 后改为 C++（BLAST+，2009） | 生信最常用工具；NCBI Toolkit 是早期最大的生信 C 代码库 |
| 1990s | ClustalW、Phred / Phrap、HMMER | C | 多序列比对、碱基识别、轮廓 HMM |
| 2000 | EMBOSS | C | 约 200 个序列分析小工具的集合，对应 Perl 时代的"工具箱"思路 |
| 2008–2009 | MAQ、**BWA**、**SAMtools 与 SAM/BAM 格式**、Bowtie（C++） | C / C++ | NGS 比对与格式标准奠基；SAM 规范至今仍是全行业接口 |
| 2013 | **STAR**（C++）、Subread / **featureCounts**（C） | C / C++ | RNA-seq 比对与计数的主力 |
| 约 2014 | **htslib** 从 samtools 中独立 | C | 成为 BAM/CRAM/VCF/BCF 读写的公共库，被几十个工具和 pysam、Rhtslib 复用 |
| 2015–2016 | HISAT2、salmon 1.x、kallisto | C++ | 伪比对 / 轻量比对 |
| 2018 | **minimap2** | C | 长读长与 assembly 比对的事实标准 |
| 2020s | fastp、DIAMOND v2、GPU 加速（NVIDIA Parabricks，C++/CUDA） | C++ | 性能继续向 SIMD 与 GPU 推进；新工具开始转向 Rust |

## 3. 为什么核心层一直是 C/C++

| 原因 | 说明 |
| :--- | :---: |
| 性能 | 比对、k-mer 计数、BAM 解压这类紧密循环，比 Python 快 10–100 倍 |
| 内存控制 | 可以精确控制数据结构布局（如 2-bit 编码碱基、FM-index、内存映射 mmap），基因组规模数据离不开 |
| SIMD 向量化 | Smith-Waterman 的条带化 SIMD 实现（如 ksw2、Farrar 算法）、`raxmlHPC-AVX2` 这类按指令集编译的变体 |
| 可被所有语言调用 | C ABI 是"通用接口"：pysam、cyvcf2（Python）、Rsamtools / Rhtslib（R）都是直接包装 htslib |
| 长寿 | 2009 年的 SAM 格式与 C 代码至今仍能编译运行；没有运行时版本问题（对比 Perl 模块、Java 版本） |

**C 与 C++ 的取舍**：纯 C（Heng Li 风格）单文件、零依赖、易于嵌入他人项目；C++ 有 STL、类、模板，适合大型代码库
（STAR、SPAdes、BLAST+），代价是编译依赖重、二进制大。

## 4. 我们的上层工具里的 C

| 上层工具 | 底层 C/C++ |
| :--- | :---: |
| pysam | htslib（C） |
| numpy、scipy | C、Fortran（BLAS / LAPACK） |
| scanpy | numpy / scipy + numba（JIT 编译到机器码）+ igraph / leidenalg（C / C++） |
| Rsamtools、Rhtslib、VariantAnnotation | htslib（C） |
| DESeq2、edgeR | Rcpp / RcppArmadillo（C++） |
| Seurat | Rcpp（C++）实现核心计算 |
| data.table | C |

## 5. 实用陷阱（排错时用得上 C 知识的地方）

| 现象 | C 层面的原因 | 处理 |
| :--- | :---: | :---: |
| 异常输入时 `Segmentation fault` 或输出静默截断 | 无边界检查；格式不规范时越界读写 | 先用 `samtools quickcheck`、`gzip -t`、`seqkit stats` 验证输入；不要把"没报错"当成"结果正确" |
| 换机器后 `Illegal instruction` | 二进制用了目标 CPU 不支持的 SIMD 指令（AVX2 / AVX-512） | 换通用编译版本（如 raxml 的 SSE3 版）或 bioconda 的通用构建 |
| 实际线程数比参数多 | 如 `samtools -@ N` 是**额外**压缩线程，主线程另算 | 按 CLAUDE.md 56 线程上限计算时加上主线程 |
| 内存远超预期 | 索引整体载入内存（STAR 人类索引约 30 GB；bwa 约 5 GB） | 并发规划按单进程内存 × 并发数；STAR 可用 `--genomeLoad` 共享 |
| `error while loading shared libraries: libhts.so.3` | 动态链接库版本不匹配（不同环境混用） | 用 `conda run -n <env>`，不要跨环境调用二进制 |
| 同一工具不同版本结果不同 | 默认参数或算法改动 | Methods 写具体版本；遇到口径问题直接读源码（C 代码可读性通常好于 Perl） |

## 6. 对我的意义

| 问题 | 判断 |
| :--- | :---: |
| 当年学 C 有用吗 | 有用：理解内存、指针、线程、链接，是读懂工具资源占用与崩溃原因的基础 |
| 需要再写 C 吗 | 不需要；确需高性能自写代码时，优先 Python + numba，其次 Rust，不选 C/C++ |
| 什么时候值得读 C 源码 | 文档没写清某个默认行为或计数口径时（如深度计数规则、MAPQ 过滤、去重判定）；源码是唯一权威来源 |
