# Bismark 与亚硫酸氢盐测序（Bisulfite-seq）的生物信息学背景

> 写于 2026-12-08。**本机现状：截至 2026-12-08，`/home/gao/.conda/envs/*/bin/` 中没有 `bismark`、`bwameth`、
> `MethylDackel`、`trim_galore`，nf-core 本地缓存中也没有 `methylseq`**（复核：
> `ls /home/gao/.conda/envs/*/bin/ | grep -iE '^(bismark|bwameth|methyldackel)'`）。
> 因此下文是依据 Bismark 官方文档与公开文献整理的工具知识，**不是本机实测**；版本相关细节以实际安装版本的 `--help` 为准。
> 姊妹文档：[perl_in_bioinformatics_tools_and_history_20261208_cn.md](perl_in_bioinformatics_tools_and_history_20261208_cn.md)
> （Bismark 属于那份文档 §1.1 的"A 类：整个工具就是 Perl"）。

## 0. 结论先行

1. **Bismark 是亚硫酸氢盐测序（WGBS / RRBS / PBAT / 单细胞 BS）的标准比对与甲基化提取工具**，由 Babraham Institute 的
   Felix Krueger 开发（2011 年发表于 *Bioinformatics*）。Perl 编写，计算核心调用 Bowtie 2（或 HISAT2）。
2. **核心思想 = "三字母比对"**：把 reads 和参考基因组都在计算机里做 C→T（以及 G→A）转换，再用普通比对器比对，
   最后回到原始序列逐个 C 判定是否甲基化。
3. **最容易静默出错的三处**：① **RRBS 不能去重**（MspI 酶切使起点天然重复）；② **用 CHH 甲基化率估计转化率只适用于
   非 CpG 甲基化极低的组织**（神经元、ES 细胞不适用，需 lambda spike-in）；③ **库类型选错（directional / non-directional
   / PBAT）会让比对率骤降却不报错**。
4. 性能替代方案是 **bwa-meth + MethylDackel**（更快）；**nf-core/methylseq** 同时支持两条路线，默认 Bismark。

## 1. 生物学与化学背景

### 1.1 DNA 甲基化

- 哺乳动物中主要是胞嘧啶 5 位甲基化（5-methylcytosine, **5mC**），几乎全部位于 **CpG** 二核苷酸。
- 序列语境按 Bismark 的惯例分三类（H = A/C/T）：

| 语境 | 定义 | 哺乳动物体细胞中的典型水平 |
| :--- | :---: | :---: |
| CpG | C 后接 G | 全基因组约 70–80% 甲基化；CpG island 多为低甲基化 |
| CHG | C 后接 H 再接 G | 通常 < 1–2%（植物中高） |
| CHH | C 后接 H 再接 H | 通常 < 1–2%；**神经元、卵母细胞、ES 细胞中可明显升高** |

- CpG 是**回文**：正链 CpG 与负链 CpG 成对，通常对称甲基化 ⇒ 下游常把两条链合并为一个 CpG 位点（Bismark
  `coverage2cytosine --merge_CpG`）。

### 1.2 亚硫酸氢盐转化

| 原始碱基 | 亚硫酸氢盐处理后 | PCR 后读出 |
| :--- | :---: | :---: |
| 未甲基化 C | U | **T** |
| 5mC | C（受保护） | C |
| 5hmC | 也受保护 | C（**与 5mC 不可区分**） |

- ⇒ 测序读到 C = 甲基化，读到 T = 未甲基化（或本来就是 T，或 C>T SNP —— 见 §5）。
- **5mC 与 5hmC 无法用普通 BS-seq 区分**；需 oxBS-seq（oxBS 中只剩 5mC，两者相减得 5hmC）或 TAB-seq。
- **酶法替代 EM-seq**（TET2 + APOBEC3A）产出的读段模式与 BS-seq 相同，DNA 损伤更小，**同样用 Bismark 分析**。
- 化学处理会大量降解 DNA，且转化后序列复杂度变低（基本只剩三种碱基）。

### 1.3 实验类型

| 类型 | 原理 | 覆盖范围 | Bismark 关键差异 |
| :--- | :---: | :---: | :---: |
| WGBS | 全基因组 | 约 2800 万个人类 CpG 中的大部分 | 需去重；比对率通常 50–80% |
| RRBS | MspI（CCGG）酶切 + 片段大小选择 | 富集 CpG island / 启动子，约占 CpG 的 5–10% | **禁止去重**；Trim Galore 需 `--rrbs` |
| PBAT / 单细胞 BS（scBS-seq 等） | 先转化后加接头，随机引物 | 视测序量 | `--pbat` 或 `--non_directional`；常用 `--local` 或单端比对 |
| 靶向 BS（捕获 / 扩增子） | 探针或 PCR 富集 | 目标区域 | 扩增子数据**禁止去重** |

### 1.4 文库方向（directional vs non-directional）

BS 转化后两条链不再互补，PCR 后存在 4 种可能的链来源：

| 缩写 | 含义 |
| :--- | :---: |
| OT | original top strand |
| CTOT | complementary to original top |
| OB | original bottom strand |
| CTOB | complementary to original bottom |

- **Directional 文库**（大多数商用 WGBS/RRBS 试剂盒，如 Illumina TruSeq Methyl、NEB EM-seq）：Read 1 只来自 OT 或 OB ⇒
  Bismark 默认只做 2 路比对。
- **Non-directional**：4 种来源都可能 ⇒ `--non_directional`，4 路比对。
- **PBAT**：Read 1 只来自 CTOT / CTOB ⇒ `--pbat`。
- **选错的后果**：一半或更多 reads 比不上，比对率异常低但**程序正常退出**。判据：看 Bismark 报告里 4 种链的分布 ——
  directional 文库中 CTOT/CTOB 应接近 0。

## 2. Bismark 的算法：三字母比对

1. **参考基因组预处理**（`bismark_genome_preparation`，一次性）：生成两个转换版基因组 —— 全部 C→T、全部 G→A，
   分别建 Bowtie 2 索引（因此索引大小约为普通索引的 2 倍）。
2. **reads 转换**：每条 read 做 C→T 版本（和 G→A 版本，non-directional 时需要）。
3. **并行比对**：转换后的 reads 分别比对到两个转换后的基因组（directional 2 路，non-directional 4 路）。
4. **唯一最佳比对**：比较各路比对得分，只保留**唯一最佳**的那一路；多路等分或多重比对的 read 丢弃
   （⇒ 这是重复区域甲基化信息缺失的原因，属设计取舍，不是 bug）。
5. **甲基化判定**：把原始（未转换）read 与原始基因组对照，逐个参考 C 位点：read 为 C ⇒ 甲基化，T ⇒ 未甲基化。
6. 结果写入 BAM 的 **`XM` 标签**（甲基化调用字符串），每个字符对应 read 一个位点：

| 字符 | 含义 |
| :--- | :---: |
| `Z` / `z` | CpG 中的 C，甲基化 / 未甲基化 |
| `X` / `x` | CHG，甲基化 / 未甲基化 |
| `H` / `h` | CHH，甲基化 / 未甲基化 |
| `U` / `u` | 语境未知（如 CN、CHN），甲基化 / 未甲基化 |
| `.` | 不是 C 位点 |

其他 tag：`XR`（read 转换方式）、`XG`（基因组转换方式）。**这些 tag 是 Bismark 下游工具依赖的接口，用别的工具改写 BAM
（如某些 `samtools` 操作、重排序）可能导致后续 `deduplicate_bismark` 或 extractor 出错** —— 尤其 PE 数据，Bismark
下游要求 read 按名称排列（Bismark 原始输出顺序），不要先 `samtools sort` 按坐标排序。

## 3. 标准流程

| 步骤 | 命令 | 产物 | 要点 |
| :--- | :---: | :---: | :---: |
| 0. 修剪 | `trim_galore`（RRBS 加 `--rrbs`；PBAT / EM-seq 按 Trim Galore 文档调整 `--clip_r1/--clip_r2`） | 修剪后 FASTQ | Trim Galore 同为 Krueger 开发、同样是 Perl；RRBS 需去掉 MspI 末端补平引入的人工 C |
| 1. 建索引 | `bismark_genome_preparation <genome_dir>` | `Bisulfite_Genome/` | 一次性；可用 `--hisat2` 建 HISAT2 版 |
| 2. 比对 | `bismark --genome <dir> -1 R1 -2 R2` | `*_bismark_bt2_pe.bam` + 比对报告 | `--parallel N`、`--non_directional`、`--pbat`、`--local` |
| 3. 去重 | `deduplicate_bismark` | `*.deduplicated.bam` | **仅 WGBS / PBAT；RRBS 和扩增子不做** |
| 4. 甲基化提取 | `bismark_methylation_extractor --bedGraph --gzip` | 各语境 txt、`.bedGraph.gz`、`.bismark.cov.gz`、M-bias 报告 | 根据 M-bias 用 `--ignore` / `--ignore_r2` 等去掉偏倚端 |
| 5. 位点级报告 | `coverage2cytosine`（可加 `--merge_CpG`） | `CpG_report.txt.gz` | 包含覆盖为 0 的位点，便于样本间对齐 |
| 6. 汇总报告 | `bismark2report`、`bismark2summary`；MultiQC 识别 Bismark 输出 | HTML | 比对率、链分布、重复率、各语境甲基化率、M-bias |

### 3.1 关键输出格式：`.bismark.cov.gz`

| 列 | 内容 |
| :--- | :---: |
| 1 | chromosome |
| 2 | start（1-based） |
| 3 | end |
| 4 | methylation percentage |
| 5 | count methylated |
| 6 | count unmethylated |

下游统计应使用第 5、6 列的**计数**，不要只用第 4 列百分比 —— 覆盖深度 1 的 100% 与深度 50 的 100% 证据强度不同。

### 3.2 M-bias

- 读段两端常有甲基化率系统偏倚（末端补平引入未甲基化 C、随机引物、接头残留）。
- M-bias 图 = 沿 read 位置的 CpG 甲基化率，**应为水平线**；两端翘起或下坠的位置在 extractor 中用 `--ignore`、
  `--ignore_r2`、`--ignore_3prime` 剪掉。
- PE 数据 Read 2 的 5' 端前 2 个碱基左右通常有偏倚（Bismark 文档建议的常见设置是 `--ignore_r2 2`，但要以本批 M-bias 图为准）。

## 4. 下游分析与替代工具

| 环节 | 常用工具 | 说明 |
| :--- | :---: | :---: |
| 比对（替代 Bismark） | bwa-meth | 基于 BWA-MEM，更快，适合大规模 WGBS |
| 甲基化提取（配 bwa-meth） | MethylDackel | 也可读 Bismark BAM |
| 一体化 | Biscuit | 同时做 SNP 与甲基化 |
| 流程 | nf-core/methylseq | `--aligner bismark`（默认）/ `bismark_hisat` / `bwameth` |
| 差异甲基化（DMC/DMR） | methylKit、DSS、dmrseq、bsseq（R / Bioconductor） | DSS 与 dmrseq 对平滑与生物学重复建模更完善 |
| 甲基化 + 等位基因 | Bis-SNP、Biscuit | 区分 C>T SNP 与未甲基化 |

## 5. 常见陷阱（重点）

| 陷阱 | 后果 | 规避 |
| :--- | :---: | :---: |
| **RRBS 做了去重** | 大量真实 reads 被删除，覆盖度锐减；结果仍"看起来正常" | RRBS / 扩增子跳过 `deduplicate_bismark` |
| **库类型设错** | 比对率异常低，程序不报错 | 先查试剂盒说明；看报告中 4 种链分布 |
| **用 CHH 甲基化率估计转化率** | 神经元、ES 细胞、卵母细胞中非 CpG 甲基化真实存在 ⇒ 低估转化率 | 用 **unmethylated lambda DNA spike-in**（转化率通常要求 ≥ 99%）；或线粒体 DNA 作为参考（有争议） |
| **C>T SNP 与未甲基化混淆** | 杂合 / 纯合 C>T 位点被误判为低甲基化 | 用 Bis-SNP / Biscuit 调用 SNP；或去掉已知 SNP 位点（如 dbSNP 常见变异） |
| **只用百分比不用计数** | 低深度位点噪声主导 | 设最小覆盖（常见 ≥ 5 或 ≥ 10）并用计数做统计 |
| **两条链 CpG 未合并** | 同一 CpG 被计为两个位点，统计独立性假设失效 | `coverage2cytosine --merge_CpG` |
| **PE BAM 被按坐标排序后再去重/提取** | Bismark 下游工具报错或配对错乱 | 保持 Bismark 原始输出顺序，排序版另存 |
| **5mC/5hmC 混合** | BS-seq 信号 = 5mC + 5hmC，在脑组织等 5hmC 高的组织中尤其明显 | 报告中写明"BS 信号包含 5hmC"；需区分时用 oxBS / TAB-seq |
| **性染色体与 X 失活** | 雌性 X 染色体上 CpG island 甲基化约 50% | 混合性别分组时单独处理性染色体或作为协变量 |

## 6. 资源与 CPU 预算（对照本机 28 核 / 56 线程上限）

- `bismark --parallel N`（旧称 `--multicore`）会启动 **N 个 Bismark 实例**，每个实例内部 directional 时 2 个、non-directional
  时 4 个 Bowtie 2 进程，再加 samtools 等 ⇒ **实际线程 ≈ N × (2 或 4) × (`-p` 值) + 额外开销**。
- 内存同样随 N 倍增（人类基因组每实例约十几 GB 级别，以实际观测为准）。
- 因此在本机设 `--parallel` 时必须按 CLAUDE.md 的 56 线程上限反推，不能直接按核数写。
- `bismark_methylation_extractor --parallel` 同样按实例倍增。

## 7. 参考文献

- Krueger F, Andrews SR. Bismark: a flexible aligner and methylation caller for Bisulfite-Seq applications.
  *Bioinformatics* 2011;27(11):1571–1572.
- Bismark 用户文档：https://felixkrueger.github.io/Bismark/
- Pedersen BS et al. Fast and accurate alignment of long bisulfite-seq reads (bwa-meth). *arXiv* 2014.
- nf-core/methylseq：https://nf-co.re/methylseq
