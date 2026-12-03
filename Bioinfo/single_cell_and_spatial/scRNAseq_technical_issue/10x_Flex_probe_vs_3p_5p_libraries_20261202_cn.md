# 10x Flex 探针式文库 vs 常规 3′/5′ 文库：原理、数据形态与分析差异

日期：2026-12-02　｜　作者：Claude Code　｜　性质：内部知识文档
首个实例：P47（Liu Yuan，293T，Flex，8 样本 / 2 pool）。标注“**P47 实测**”的是本机在真实数据上量出来的；其余为 10x 官方文档或领域常识，**未在本机逐条验证**，用前请对照所用 chemistry 版本的官方说明。

## 0. 结论（先读这四条）

1. **本质区别在“测序读到的是什么”。** 3′/5′ 读到的是由转录本逆转录来的 cDNA；Flex 读到的是与转录本杂交、连接后的**合成探针 DNA**。⇒ Flex 的 R2 里**没有转录本本身的碱基**（P47 实测：88.5% 的 R2 前 50 nt 与探针库逐字相同）。
2. **由此 Flex 天然做不了任何依赖转录本序列的分析**：SNV / allele / 碱基编辑判定、isoform、新转录本、RNA velocity、未设计探针的转基因或载体转录本（Cas9、base editor、GFP 等）。这不是深度或 BAM 的问题，补发 BAM 也一样。
3. **Flex 的强项是固定样本与多重化**：先固定、后上机，样本收集与上机时间解耦；多个样本用 probe barcode 混入同一通道，降低通道批次。代价是**同 pool 样本共享 GEM 与 ambient**，并非完全独立观测。
4. **拿到数据先判定是哪种文库，再选流程。** 最快的判据：`config.csv` 里有没有 `probe-set`；R2 是否 ~90 nt 且前 50 nt 命中探针库；cell barcode 是否 26 nt；FASTQ 套数是否少于样本数（§5）。把 Flex 当 3′ 处理，会在 QC、拆样、ambient、独立性四处静默出错（§4）。

## 1. 分子原理对比

| 维度 | 常规 3′（v3/v4） | 常规 5′（v2/v3） | Flex（Fixed RNA Profiling） |
| :--- | :---: | :---: | :---: |
| 样本状态 | 新鲜活细胞/细胞核 | 新鲜活细胞/细胞核 | 甲醛固定细胞/细胞核，可用 FFPE 切片 |
| 捕获对象 | poly(A) 尾（oligo-dT） | 转录本 5′ 端（template switching） | **成对探针**（左右两半）杂交到目标转录本相邻位置 |
| 进入测序的分子 | 转录本 3′ 端的 cDNA | 转录本 5′ 端的 cDNA | 两半探针**连接（ligation）**后形成的完整探针 |
| 信息来源 | 转录本序列 | 转录本序列 | **探针序列**（只告诉你“哪个探针被连接成功”） |
| 基因范围 | 全转录组（含 lncRNA、带 poly(A) 的转基因） | 全转录组 | **只有面板里设计了探针的基因** |
| 计数单位 | 基因（UMI） | 基因（UMI） | 探针 UMI → 按基因汇总 |
| 多重化 | 需另加 CellPlex / HTO 等 hashing | 同左 | **探针自带 probe barcode**，原生多重化 |

**P47 实测的 Flex R2 结构（90 nt）**：50 nt 探针 + 常量 capture/linker + 10 nt probe barcode。R1 为 28 nt（16 nt GEM barcode + 12 nt UMI），I1/I2 各 10 nt。

## 2. 数据形态：拿到手的东西长什么样

| 项 | 常规 3′/5′ | Flex（P47 实测） |
| :--- | :---: | :---: |
| FASTQ 套数 | 通常一个样本一套 | **一个 pool 一套**（P47：2 套 FASTQ 对应 8 个样本） |
| 样本标签在哪 | index read（I1/I2）或 hashing 文库 | **R2 末端的 probe barcode**；I1/I2 只区分 pool |
| cell barcode | 16 nt | **26 nt** = 16 nt GEM + 10 nt probe barcode |
| 同一 GEM 内 | 一般只有一个样本的细胞 | **可含多个样本的细胞**（P47：同 pool 两两 GEM 重叠 11.4–17.4%） |
| Cell Ranger 入口 | `cellranger count` | `cellranger multi` + `probe-set` CSV |
| 输出 | 每样本 filtered/raw 矩阵 | `per_sample_outs/<样本>/` 下的 filtered/raw 矩阵，外加**探针级矩阵** `sample_raw_probe_bc_matrix.h5` |
| BAM | 比对到基因组，可看 reads | 若生成，比对的也是探针序列 |

**P47 实测的面板事实**（人类 `Chromium_Human_Transcriptome_Probe_Set_v1.0.1_GRCh38-2020-A`）：54,580 条探针，长度全部 50 nt，覆盖 19,074 个基因；进入表达矩阵的 18,082 个（992 个基因的探针全部 `included=FALSE`）。大多数基因有 3 条探针，1,830 个基因只有 1 条。

## 3. 各分析任务的可行性

| 分析任务 | 3′ | 5′ | Flex | Flex 不行的原因 |
| :--- | :---: | :---: | :---: | :--- |
| 基因表达、聚类、注释、pseudobulk DE | ✅ | ✅ | ✅ | — |
| FFPE / 存档样本 | ❌ | ❌ | ✅ | — |
| 多时间点样本攒到一起再上机 | 受限 | 受限 | ✅ | 固定后可保存 |
| SNV / allele / 碱基编辑判定 | 有限（仅限 reads 覆盖的末端） | 有限 | ❌ | 读的是探针，原转录本上的变异不进入测序数据 |
| 线粒体 DNA 变异（mtDNA lineage tracing） | 有限 | 有限 | ❌ | 同上；且 P47 面板 chrM 仅 12 个基因、每基因 1 条探针，覆盖 600 bp（3.62%） |
| isoform / 剪接 | 末端有限 | 末端有限 | ❌ | 每个基因只有 1–3 个固定位置的探针 |
| RNA velocity | ✅（靠 intronic reads 区分 spliced/unspliced） | ✅ | ❌ | 没有覆盖内含子的 reads 可用来估计 |
| 新转录本 / 融合 / 病毒或载体转录本 | ✅（带 poly(A) 即可） | ✅ | ❌（除非定制探针） | 面板外的序列根本没有探针 |
| 外源基因（Cas9、base editor、GFP、gRNA）表达 | 3′ 可测带 poly(A) 的 | 同左 | ❌（除非定制探针） | 同上 |
| TCR/BCR V(D)J | ❌ | ✅ | ❌ | V(D)J 需 5′ 化学 |
| CRISPR screen 的 gRNA 捕获 | ✅（Feature Barcode） | ✅ | 不在本文范围，查当期 10x 兼容性说明 | — |

**探针信号下降能否当作“编辑”的间接证据？** 机制上，如果编辑位点落在探针足迹内（尤其是连接点），杂交或连接效率会下降，表现为该探针 UMI 下降。但这条路有三重阻断：落点概率低；常见位点多半不在面板内；多数基因有 3 条探针、可以互为内参，而**单探针基因（如全部 MT 基因）的“探针失效”与“表达下降”完全无法区分**。⇒ 最多是探索性观察，**任何情况下都不构成编辑证据**。

## 4. 把 Flex 当 3′ 处理时会静默出错的地方

| 环节 | 常规做法 | 在 Flex 上的后果 | 正确做法 |
| :--- | :--- | :--- | :--- |
| 拆样 | 按 FASTQ 文件名或 I1/I2 拆 | 只能拆出 pool，样本混在一起 | 用 `cellranger multi` 按 probe barcode 拆 |
| barcode 处理 | `bc[:16]` 或 `split("-")[0]` 后取 16 nt | 不同样本的同一 GEM barcode 被合并 | 保留完整 26 nt |
| 比对计数 | STARsolo / kallisto 比对基因组或转录组 | R2 是探针不是 cDNA，结构不兼容（不是调参能解决的） | 用 Cell Ranger + 对应 probe set；其他工具对 Flex 的支持本机未验证 |
| MT% 阈值 | 套“>10–20% 剔除” | P47 实测 MT% 均值仅 1.1%（只量化 11 个 MT 基因），阈值等于没设 | 逐样本 MAD 自适应阈值，不跨平台套数字 |
| ambient | 把 raw 矩阵当作该样本自己的背景 | 同 pool 样本共享背景；P47 decontX ρ 中位 0.24–0.37 里含其他样本的转录本 | 按“pool 内多样本”解读 ρ，不当作单样本 soup |
| doublet | 按常规上样量预期 | 多重化后单通道总细胞数高；P47 scDblFinder 标记 15–22%（QC 前） | 逐样本运行；同质细胞系 recall 本就偏低，主分析与剔除臂各跑一遍 |
| 样本独立性 | 一个样本一个通道，默认独立 | 同 pool 样本共享 GEM 与背景 | 设计矩阵里把 pool 当作批次；组别与 pool 共线时不可识别 |
| 深度 | 每个通道各自控制 | 同 pool 内各样本的 reads 分配取决于上样比例；P47 `Reads in cells` 最大/最小差 2.98× | 对比前查深度是否均衡，必要时做下采样敏感性分析 |

## 5. 拿到数据时如何判定是哪种文库

| 检查 | 命令 / 位置 | Flex 的表现 |
| :--- | :--- | :---: |
| Cell Ranger 配置 | `grep -i probe <outs>/config.csv` | 有 `probe-set,...csv` 行；`[samples]` 段有 `probe_barcode_ids` |
| FASTQ 读长 | `zcat R2.fastq.gz \| head -4000 \| awk 'NR%4==2{print length($0)}' \| sort \| uniq -c` | R2 约 90 nt（3′ 常见 90–91，**仅凭读长不能区分**） |
| R2 是否为探针 | 取 R2 前 50 nt 与 `probe_set.csv` 做精确匹配 | 绝大多数命中（P47：88.5%） |
| barcode 长度 | `zcat barcodes.tsv.gz \| head` | 26 nt + `-1` |
| 样本数 vs FASTQ 套数 | 对照送样单 | 样本数是 FASTQ 套数的 4 倍、16 倍等 |
| 输出目录结构 | `ls outs/` | 有 `per_sample_outs/`、`multiplexing_analysis/` |

P47 的复现脚本：`/home/gao/projects_2026Q4/47_Liu_Yuan_scRNA/data_format/evidence_scripts/`（`1_r2_read_anatomy.py`、`2_probe_barcode_demux_check.py`、`3_mt_probe_footprint.py`）。

## 6. 按研究问题选平台（我方决策用）

平台由我方决定。项目进来时先问“研究问题需要转录本序列吗”：

| 研究问题 | 推荐 | 理由 |
| :--- | :---: | :--- |
| 细胞类型 / 状态 / 处理引起的表达变化 | Flex 或 3′ 均可 | Flex 灵敏度高、批次少；3′ 覆盖全转录组 |
| 样本是 FFPE，或需跨时间点收集 | Flex | 3′/5′ 需要新鲜活细胞 |
| 需要检测转基因 / 编辑器 / 报告基因的表达 | 3′（或 Flex + 定制探针） | 标准 Flex 面板没有这些序列 |
| 碱基编辑、SNV、mtDNA 变异 | 不能用 Flex；单细胞层面需专门的方法，或改用 DNA 层面的 amplicon / genotyping | Flex 读不到转录本碱基 |
| RNA velocity、isoform | 3′/5′ | Flex 没有相应信息 |
| TCR/BCR | 5′ | V(D)J 只在 5′ |

**P47 的教训**：客户问题是“编辑效应能否在单细胞数据里检出”，而数据是 Flex。表达层面能回答一部分；碱基层面无法回答。若在建库前就识别出这一点，可以加做 DNA amplicon，或为编辑相关转录本加定制探针。⇒ **涉及编辑、变异或外源序列的项目，建库前就要核对平台与研究问题是否匹配。**

## 7. 相关文档

- P47 数据格式实测（本文主要的实测来源）：`/home/gao/projects_2026Q4/47_Liu_Yuan_scRNA/data_format/P47_10x_Flex_data_format_1125.md`
- P47 数据形式、质量与已完成步骤：`/home/gao/projects_2026Q4/47_Liu_Yuan_scRNA/docs/P47_data_quality_steps_rationale_1202_cn.md`
- ambient 方法对比：`ambient_RNA_SoupX_decontX_CellBender_20261119.md`（同目录）
- raw/filtered、barcode、AnnData 基础：`../scRNAseq_best_practices/scRNAseq_refresh_1_data_objects_and_upstream_20260914.md`
