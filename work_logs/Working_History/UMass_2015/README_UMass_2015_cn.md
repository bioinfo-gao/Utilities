# UMass 2015：PacBio 长读长 CRISPR / HDR / indel 分析代码索引

> 2026-12-08 整理。`original_recovered/` 是原件（只做过**去重**，内容未改）。所有代码是 **Python 2**（`print "..."`、制表符/空格混用），未做重构，也**未运行**。
> 来源：旧 GitHub 账号 UMMS-projects 仓库（克隆）+ 邮件附件（biology.gao，2015-02 至 07，Horae Gene Therapy Center）。逐文件来源见 §6。

## 1. 这些代码在做什么（来自 2015-05-04 组会幻灯片的步骤顺序）

幻灯片 `GZ-05-04-2015.pptx` 把流程写成：reads 按 barcode 拆分 → 去重复 reads → 建本地 BLAST 库 → 用校正后的参考序列 blastn → 每条 read 只留最佳 hit → BLAST 比对转 fasta（保留连字符 gap）→ 筛出含靶点的 reads → 抽出特异插入/缺失 → 统计长度分布；最后用 Bowtie2/Samtools/IGV 展示。

| 步骤 | 脚本 | 输入 → 输出 |
| :--- | :---: | :---: |
| 0 读段长度/质量概览 | `alignment-quantity-selector/reads_length_and_quality.py` | fastq → 每种长度的 reads 数和平均质量（质量封顶 40） |
| 0 按长度+质量选读段 | `alignment-quantity-selector/data_selector.py` | `pacbio.filtered_subreads.fastq` → 长度 1800–2600 且平均质量 ≥ 38.5 的 reads（文件名中的 CCS_18K_26K_38.5 即此判据） |
| 1.1 按 barcode 拆分 | `separate_barcode_fastq.py` | 6 个 barcode 及其反向互补（gacttcag 等）→ 每个样本一个 fastq |
| 1.2 去重复 reads | `rm_repeated_fasta.py` | fasta → 按 SEGUID 去重（Biopython） |
| 1.x fastq 转 fasta | `fastq2fasta.py`（`useful-tools/`、`Sg5/`） | Biopython `SeqIO.convert` |
| 2 建库 / 比对 | `mkblastdb.sh`、`useful-tools/makeblastdb.sh`、`blast.sh` | `makeblastdb` 建库；`blastn -query wt_ref_corrected_by_reads.fa`，`-evalue 1`，描述/比对条数上限 100000 |
| 3 每条 read 留最佳 hit | `keep_one_hit.py` | BLAST 文本 → 每个 query 只保留第一个 hit |
| 4 BLAST 转带 gap 的 fasta | `blast2fasta_with_ref_and_hyphen.py` | 用正则从 query 序列里找靶点两侧标志序列，输出参考和 read 的带连字符比对 |
| 5–6 抽插入 | `get_insertion_with_hyphen.py` | 按靶点左右标志序列把 reads 分成 insert / remaining / other |
| 7 抽缺失 | `get_complement_character.py` | 在 remaining 里找靶点 6 个核心位置的 gap，输出 del 计数文件 |
| 7b 保留缺失≥1 | `scripted-not-used/step11extract_del_inclusive.py` | 只留 gap 数 ≥ 1 的记录（未被使用） |
| 8 统计长度分布 | `get_insert_statistics.py`、`get_del_statistics.py` | 每个长度对应多少 reads → `*_specific_insert/gap_length_and_count.txt` |
| 9 HDR 分类 | `get_HDR.py`（每个样本一份） | 靶点上下游各一个标记碱基 → unchanged / up / down / both（both = HDR）；输出 `*_HDR_count.txt` |
| 9b 编辑分类 | `get_editing.py` | 同上思路，用 `C-*C-*T-*G-*G-*G-*G-*A-*T-*C-*C`（上游）和 `G-*A-*A-*C-*G-*A-*G-*G-*C-*G-*G`（下游）两个模式，分 unchanged/up/down/both/unidentified |
| 10 Bowtie2 对照 | `useful-tools/step8_1_bowtie2_build.sh`、`step8_2_bowtie2_all_3.sh` | `bowtie2-build` 建参考；`--very-sensitive-local` 比对、samtools 排序建索引（大部分行被注释掉，是当时多次试跑的痕迹） |

**重要约定（读代码前必看）：** 脚本里输入输出文件名是**硬编码**的，样本前缀（`Wt_`、`Sg2_`、`Sg5_`）要手改。所以同一个脚本在不同样本目录里有“只差前缀”的副本；完全相同的副本已去重，只差前缀的保留。

## 2. 目录结构

| 路径（相对 original_recovered/） | 文件数 | 说明 |
| :--- | :---: | :---: |
| `github_UMMS-projects/alignment-quantity-selector/` | 2 | 步骤 0 的两个脚本 |
| `github_UMMS-projects/PacBio-indel-script/_shared_Wt-prefix_versions/` | 10 | **共用版**：Wt/Sg2/Sg5 各目录里字节完全相同的脚本只留一份（使用 `Wt_` 前缀的版本），其余重复已删除 |
| `github_UMMS-projects/PacBio-indel-script/Wt-Sg2/{Wt,Sg2}/` | 4 | 该组样本特有的 `get_HDR.py` 和 `*_HDR_count.txt` |
| `github_UMMS-projects/PacBio-indel-script/Wt-Sg5/{Wt,Sg5}/` | 11 | 同上，外加 Sg5 的 blast.sh / mkblastdb.sh / fastq2fasta.py、改成 `Sg5_` 前缀的 `keep_one_hit.py` / `rm_repeated_fasta.py` / `blast2fasta_with_ref_and_hyphen.py`、参考序列 `wt_ref_corrected_by_reads.fa` |
| `github_UMMS-projects/scripted-not-used/` | 2 | 当时写了没用的脚本 |
| `github_UMMS-projects/useful-tools/` | 4 | 建库、比对的 shell 脚本 |
| `email_attachments/` | 7 | 邮件附件里独有的内容：质量 QC 脚本 3 个、早期版 `blast2fasta_with_ref_and_hyphen.py`、2 个组会 pptx、1 篇论文 PDF |

## 3. 各样本版本的差异（实测 diff）

| 文件 | 差异 |
| :--- | :---: |
| 4 份 `get_HDR.py`（Wt-Sg2/Wt、Wt-Sg2/Sg2、Wt-Sg5/Wt、Wt-Sg5/Sg5） | 4 份**互不相同**（哈希不同）。逐行 diff 只做了 Wt 与 Sg5 版：输入输出前缀不同，**标志序列与标记碱基也不同**；Sg2 版未逐行比对。Sg5 版：上游模式 `T-*G-*T-*A-*C-*C-*A-*T-*G-*T-*A`（标记碱基 C）、下游模式 `G-*A-*A-*C-*G-*A-*G-*G-*C-*G-*G`（标记碱基 A）；Wt 版：上游模式 `C-*C-*T-*G-*G-*G-*G-*A-*T-*C-*C`（标记碱基 G）。（推断：Sg5 的 HDR 供体在靶点上游引入了 G→C 改变，代码未直接说明） |
| `email_attachments/blast2fasta_with_ref_and_hyphen.py` 与共用版 | 邮件版只有 1 个标志模式 `re_pattern`；共用版有 `re_pattern1` + `re_pattern2` 两个，两个都命中才保留 read（更严）。邮件版是较早版本 |
| `Sg5/…` 的 keep_one_hit、rm_repeated_fasta、blast2fasta_with_ref_and_hyphen | 与共用版只差输入输出文件前缀（`Sg5_` vs `Wt_`） |
| `*_HDR_count.txt` | 各样本上游/下游变化的计数结果（如 Wt-Sg5/Sg5 上游 `-` 359、T 14、G 21、A 3），是当时运行的真实输出，不是代码 |

## 4. email_attachments/ 里独有的文件

| 文件 | 功能 |
| :--- | :---: |
| `cycle_quality_checker.py` | 作者 Zhen Gao，2015-05-28。读 `H4sample.fastq.txt`，按测序 cycle（read 长 151）统计 Phred33 平均质量与标准差，输出 `cycle_quality_std.txt` |
| `cycle_quality_std.txt` | 上面脚本的样例输出：Cycle / Ave / Stdev 三列 |
| `figure_making.R` | 读 `cycle_quality_std.txt`，画“Quality for each cycle”柱状图（带标准差误差线），输出 `quality_vs_cycle.png` |
| `alignment_assembly.pptx` | 2015-04-21 组会：rAAV 短发夹通过模板跳转形成分子内双链结构（PacBio 数据分析），含 reads 分析步骤（Bowtie2 路线） |
| `GZ-05-04-2015.pptx` | 2015-05-04 组会：从原始 reads 到染色体重组相关插入缺失的检测，即 §1 的步骤顺序 |
| `RNA-2013-Jiang-1745-54.pdf` | 论文 *Rational design of microRNA−siRNA chimeras for multifunctional target suppression*，RNA 2013;19:1745–1754，与代码无关，作个人资料留存 |

## 5. 已去重与未保存

| 项目 | 说明 |
| :--- | :---: |
| 已删除的完全重复副本 | 48 个，逐条记录（被删路径、保留路径、SHA-256 前 16 位）在 [DUPLICATES_removed.tsv](DUPLICATES_removed.tsv)。删除的是我 2026-12-08 复制出来的副本，GitHub 仓库和邮件原件未动 |
| 未保存 | 20 MB 的 BLAST 输出 `outputSg5_blast_max_num.txt`；`.swp` 文件；`y`、`y.pub`（疑似密钥，未读取、未复制） |

## 6. 来源

- GitHub 旧账号仓库 UMMS-projects：`alignment-quantity-selector/`、`PacBio-indel-script/`、`scripted-not-used/`、`useful-tools/`。
- 邮件附件（biology.gao）：2015-05 的 `14d1e1531bc23c00`、`14d2c4959a5b257f`、`14d9fe6836527626` 三封。
- 所有文件均未经运行验证；分类判据与靶点序列来自代码本身，是否与最终发表结果一致未核对。
