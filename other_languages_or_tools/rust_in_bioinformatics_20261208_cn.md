# Rust 语言及其在生物信息学中的应用

> 写于 2026-12-08。§1 为本机实测（附复核命令）；§2–§5 为依据公开文献与项目文档的综述，**未逐条查证原始出处**，
> 年份可信，标"约"处为近似值。
> 姊妹文档：[perl_in_bioinformatics_tools_and_history_20261208_cn.md](perl_in_bioinformatics_tools_and_history_20261208_cn.md)
> —— Perl 是生信的"上一代胶水"，Rust 正在成为"新一代高性能核心"，两篇可对照读。

## 0. 结论先行

1. **Rust 是 2020 年代生信新工具的主力实现语言之一**，接替的是 C/C++ 的位置（高性能核心），**不是** Python/R 的位置
   （分析与统计）。典型代表：sylph、skani、alevin-fry、varlociraptor、noodles、rust-bio，以及 **salmon 2.x**。
2. **本机已经在用 Rust 工具，且有一处需要注意**：`splicing` 环境里的 **salmon 2.7.0 是 Rust 重写版**，而 `DE_R45`
   环境的 salmon 1.10.3 与 nf-core/rnaseq 模块里的 salmon 1.10.1 是 C++ 版（§1.2）。**同一批样本必须用同一版本**，
   报告 Methods 必须写明版本号。
3. **我们更常间接用到 Rust**：Python 里的 polars、pydantic-core、tokenizers、safetensors，以及 uv、pixi 等环境工具的核心都是 Rust（§1.3）。
4. **对我的意义 = 会选、会用、会记版本，不需要会写**。只有需要自写高性能工具（如自定义 k-mer 统计、超大 FASTQ 处理）时才值得学。

## 1. 本机实测

### 1.1 conda 环境中的 Rust 可执行文件

判定方法：ELF 二进制中含 Rust 运行时字符串（`/rustc/` 或 `rust_begin_unwind`）。复核：

```bash
grep -ca '/rustc/' /home/gao/.conda/envs/<env>/bin/<tool>     # >0 即含 Rust 代码
```

截至 2026-12-08 扫描 `/home/gao/.conda/envs/*/bin/` 的结果：

| 工具 | 所在环境 | 用途 |
| :--- | :---: | :---: |
| salmon 2.7.0 | splicing | 转录本定量（Rust 重写版，见 §1.2） |
| skani 0.2.0 | mag_biobakery | 基因组 / MAG 间 ANI 计算 |
| uv / uvx | splicing | Python 包管理器 |
| pixi | qc_env | conda 生态的环境管理器 |
| prek | regular_bioinfo, taxprofiler | git pre-commit hook 运行器 |
| rsvg-convert | regular_bioinfo | SVG 渲染（librsvg 已迁移到 Rust） |

### 1.2 salmon 的两个版本：C++ 1.x 与 Rust 2.x

| 位置 | 版本 | 二进制中 `/rustc/` 字符串数 | 实现 |
| :--- | :---: | :---: | :---: |
| `/home/gao/.conda/envs/splicing/bin/salmon` | 2.7.0 | 41 | **Rust** |
| `/home/gao/.conda/envs/DE_R45/bin/salmon` | 1.10.3 | 0 | C++ |
| nf-core/rnaseq 本地缓存的 salmon 模块 | 1.10.1 | — | C++（容器） |

- 2.7.0 二进制中可见其自身源码路径 `crates/salmon-cli`、`salmon-core`、`salmon-align`、`salmon-quant`、`salmon-eqclass`，
  依赖 `piscem-rs`、`sshash-lib`（索引）、`noodles-*`（BAM/SAM/GTF 解析）、`needletail`（FASTQ 解析）、`rayon`（并行）。
  复核：`strings -a /home/gao/.conda/envs/splicing/bin/salmon | grep -oE 'crates/salmon-[a-z]+' | sort -u`
- **未验证**：1.x 与 2.x 的索引格式是否互通、定量结果差异多大。在弄清之前按两条规则处理：
  ① **同一批样本只用一个版本**（索引与定量都用同一版本构建）；② 报告 Methods 写明具体版本号，不只写 "Salmon"。

### 1.3 Python 中的 Rust 扩展（间接使用）

`site-packages` 中含 Rust 运行时的扩展模块：

| 包 | 所在环境 | 作用 |
| :--- | :---: | :---: |
| polars | majiq、qc_env、regular_bioinfo、splicing | 高性能 DataFrame（pandas 替代） |
| pydantic_core | 5 个环境 | 数据校验（很多工具的依赖） |
| rpds | 6 个环境 | 持久化数据结构（jsonschema 依赖） |
| tiktoken / tokenizers / safetensors / hf_xet | regular_bioinfo、scanpy_ana 等 | 大模型 / Hugging Face 生态 |

## 2. Rust 语言本身

| 年份 | 事件 |
| :--- | :---: |
| 2006 | Graydon Hoare 个人项目起步 |
| 2009 | Mozilla 开始赞助（目标：写一个更安全的浏览器引擎，即后来的 Servo） |
| **2015** | **Rust 1.0** 发布，承诺稳定性向后兼容 |
| 2015 / 2018 / 2021 / 2024 | 四个 edition（版本内语法演进，不同 edition 的 crate 可混用） |
| 2021 | Rust Foundation 成立（AWS、Google、Microsoft、Mozilla、华为等） |
| 2022 | Linux 内核 6.1 开始接受 Rust 代码 |
| 2020s | Stack Overflow 开发者调查中连续多年"最受喜爱/最受推崇语言"；美国政府网络安全机构公开建议转向内存安全语言 |

### 2.1 核心设计

| 特性 | 说明 | 对比 |
| :--- | :---: | :---: |
| **所有权与借用检查** | 编译期保证没有悬垂指针、重复释放、数据竞争 | C/C++ 的这些错误是运行期 segfault 或静默错误结果 |
| **无垃圾回收** | 内存在所有者离开作用域时释放 | 性能可预测，与 C/C++ 同级；Java/Go 有 GC 停顿 |
| **零成本抽象** | 迭代器、泛型、trait 编译后与手写循环一样快 | Python 的抽象有运行开销 |
| **无畏并发** | 数据竞争在编译期被拒绝；rayon 一行把 `iter()` 改成 `par_iter()` | C++ 多线程 bug 极难复现 |
| **cargo + crates.io** | 统一的构建、依赖、测试、文档工具 | C/C++ 的 Make/CMake/autotools 是安装痛点的主要来源 |
| **静态单文件二进制** | 部署极简单 | Perl / Python 工具常因运行时依赖出错 |
| 代价 | 学习曲线陡（借用检查器）、编译慢、科学计算生态不如 Python/R | — |

## 3. Rust 在生物信息学中的应用

### 3.1 为什么生信适合 Rust

- 生信核心计算是**大文件流式解析 + 哈希 / k-mer / 比对的紧密循环 + 多线程** —— 正是 C/C++ 的传统领域，而 Rust 在同等
  性能下消除了 C/C++ 最常见的一类 bug（越界、use-after-free、线程竞争）。生信 C 工具在异常输入上 segfault 或静默输出错误结果是常见现象。
- **安装与分发简单**：cargo 构建 + 静态链接 ⇒ Bioconda 打包简单，跨平台问题少。
- 学术开发者越来越多从 Python 原型直接转 Rust 实现，跳过 C++。

### 3.2 主要工具与库（按领域）

| 领域 | 工具 / 库 | 说明 |
| :--- | :---: | :---: |
| **基础库** | rust-bio | 通用算法库（序列比对、FM-index、模式匹配）；Köster 2016 *Bioinformatics* |
| | rust-htslib | htslib 的 Rust 绑定（读写 BAM/VCF/CRAM），依赖 C 库 |
| | **noodles** | **纯 Rust** 实现 SAM/BAM/CRAM/VCF/BCF/GFF/GTF/FASTA/FASTQ 等格式；salmon 2.x 即使用它 |
| | needletail | 极快的 FASTA/FASTQ 解析与 k-mer 迭代 |
| **RNA-seq / 单细胞** | **salmon 2.x** | 本机实测为 Rust（§1.2） |
| | alevin-fry、simpleaf、piscem | COMBINE Lab（Rob Patro）的单细胞 / 定量工具链；alevin-fry 2022 *Nature Methods* |
| | oarfish | 长读长转录本定量 |
| **宏基因组 / 比较基因组** | **sylph** | 宏基因组物种 profiling，速度极快；2024 年发表 |
| | **skani** | ANI 计算（本机 mag_biobakery 已装）；2023 *Nature Methods* |
| | sourmash（核心） | MinHash / FracMinHash 草图比较，核心库为 Rust，接口为 Python |
| **变异检测** | varlociraptor | 基于贝叶斯潜变量模型的变异判定（肿瘤 / 正常、多样本）；Köster 组 |
| **测序数据处理** | chopper、nanoq | 长读长按长度 / 质量过滤 |
| | rasusa | 按目标深度随机下采样 reads |
| | deacon | 宿主序列去除（host depletion） |
| **覆盖度与轨道格式** | d4tools（D4 格式） | 高效存储与查询全基因组深度；Quinlan 实验室 |
| | perbase | 逐碱基深度与碱基计数 |
| | bigtools | bigWig / bigBed 读写 |
| **病毒基因组** | Nextclade | 病毒序列比对、分型与 QC，Rust 重写后可在浏览器内运行（WebAssembly） |
| **通用数据处理** | polars | 大表格处理（GWAS 汇总统计、计数矩阵） |
| | biobear | 基于 noodles + DataFusion，用 SQL / DataFrame 查询基因组文件 |
| **环境与打包** | uv、pixi | Python / conda 生态的新一代快速包管理器 |

### 3.3 与 Python / R 的连接方式

- **PyO3 + maturin**：把 Rust 写成 Python 扩展模块（polars、sourmash、pydantic-core 都是这种结构）。
  这是"Python 写流程，Rust 写热点"的主流模式。
- **extendr**：R 的 Rust 绑定，使用远少于 PyO3。
- 命令行工具形式：大多数生信 Rust 工具直接以 CLI 形式进入 Nextflow / Snakemake 流程，与语言无关。

### 3.4 局限

| 局限 | 说明 |
| :--- | :---: |
| 统计与可视化生态弱 | 没有对应 Bioconductor / scanpy / ggplot2 的东西；Rust 不会进入"分析层" |
| htslib 仍是 C | 很多工具仍通过 rust-htslib 依赖 C 库；noodles 是纯 Rust 替代但功能覆盖仍在追赶 |
| 开发门槛 | 学术项目人手少，借用检查器让快速原型变慢 |
| GPU | CUDA 生态仍以 C++ / Python 为主 |
| 新工具成熟度 | 部分工具仍是 0.x 版本（如本机 skani 0.2.0），接口和输出格式可能变动 |

## 4. 语言代际对照：生信里的四层分工

| 层 | 1990s–2000s | 2010s | 2020s |
| :--- | :---: | :---: | :---: |
| 高性能核心 | C / C++ | C / C++、Java | C / C++、**Rust** |
| 胶水与流程 | **Perl**、shell | ~~Python、Snakemake、Nextflow~~ → **Bash 为主**；Snakemake、Nextflow 已出现 | Nextflow / nf-core、Snakemake |
| 统计分析 | S / R | R / Bioconductor | R / Bioconductor、Python |
| 通用分析 / ML | Perl、Python | ~~Python~~ → **日常分析 R 主导**；Python 在工具开发与 ML 人群中上升 | Python（底层大量 Rust / C++ 扩展） |

> 2010s 列已按用户亲历更正（原说法划去保留），理由见
> [python_mainstream_claim_2015_reflection_20261208_cn.md](python_mainstream_claim_2015_reflection_20261208_cn.md)。

## 5. 对我工作的建议

| 情景 | 建议 |
| :--- | :---: |
| 选工具 | 同等功能下 Rust 实现通常更快、更少崩溃，可优先考虑；但 0.x 版本要关注输出格式变动 |
| salmon 版本 | **同一批样本不混用 1.x 与 2.x**；Methods 写具体版本；与 nf-core/rnaseq（1.10.1）结果对比前先确认版本 |
| 安装 | 一律 `mamba install -c bioconda <tool>`（预编译二进制），无需 Rust 工具链；本机未装 `cargo` / `rustc` |
| 大表格（> 内存一半） | 可用 polars 替代 pandas（惰性求值 + 多线程） |
| 自写高性能代码 | 先 Python + numba/numpy；确实需要时再考虑 Rust（PyO3），不考虑 C++ |
| 是否学 Rust | 不必；了解所有权概念足以读懂工具的报错与文档 |
