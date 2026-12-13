# 两个缺口详解：GeoMx 与 Spotfire（技术背景 + 与你已有技能的对应）

> 配套文档：`/home/gao/Utilities/company/Application/Job_Description_analysis_20261210_cn.md`（职位分析）
> 读者：你本人（内部，中级以上读者）。日期：2026-12-10。
> **来源声明：** 本文是我凭已有知识写的，**没有联网逐条核对**；凡带具体数字的默认阈值/版本，用之前以 NanoString 官方 vignette 和 Spotfire 官方文档为准。我另在本机 R 环境里没有找到 GeomxTools 等包（只做了一次粗略查找，**不是"已确认没装"**）。

---

# 第一部分：GeoMx DSP

## 1. 它到底测什么

**GeoMx 不是成像平台，是"按区域切下来的 bulk"。** 流程：

| 步骤 | 做了什么 | 对分析的影响 |
| :--- | :---: | :---: |
| ① 染色 | 组织切片同时做 RNA 探针杂交（每个探针带一段**紫外可裂解的寡核苷酸条形码**）+ 荧光形态标记（如 PanCK 标上皮/肿瘤、CD45 标免疫、SYTO13 标细胞核） | 形态标记决定"怎么切分区域" |
| ② 选区 | 操作员在荧光图上圈 ROI（Region of Interest）；可再按标记**分割成 AOI**（Area of Interest，如同一个 ROI 内 PanCK+ 与 PanCK− 两部分） | **观测单位 = 一个 AOI（也常被笼统叫 segment）**，不是细胞也不是网格 spot |
| ③ 收集 | 紫外光只照射选定区域，条形码被裂解，吸管吸出放进 96 孔板的一个孔 | 一个孔 = 一个 AOI = 一个样本 |
| ④ 建库测序 | 孔内条形码 PCR 加 Illumina 接头和索引，混库测序 | **测的是条形码，不是 mRNA**，所以没有 UMI 去重的传统含义 |
| ⑤ 转计数 | NanoString 的 GeoMx NGS Pipeline 把 FASTQ 转成每个 AOI 一个 **DCC** 文件 | 输入格式是 DCC + **PKC**（探针定义文件）+ 标注 xlsx |

**关键差异：** 一个 AOI 里常有几十到几千个细胞，所以数据本质是**小规模 bulk**，不是单细胞，也不是 Visium 的 55 µm 规则网格。没有"spot 邻居"，空间坐标虽然有，但**主流分析不做空间自相关**，而是按组做差异比较。

## 2. 全转录组版（WTA）规格〔凭记忆，用前核对〕

| 项 | 内容 |
| :--- | :---: |
| 全称 | Whole Transcriptome Atlas（Human WTA，另有 Mouse WTA） |
| 覆盖 | 约 18,000 个蛋白编码基因（探针杂交，**不是随机测全长转录组**） |
| 对照探针 | 一组**负探针**（目标序列在人类基因组里不存在），用来估计背景 |
| 对比：panel 版 | 如 Cancer Transcriptome Atlas（约 1,800 基因），基因少、测序便宜 |

## 3. 分析流程与"必须偏离默认"的地方

### 3.1 标准流程（NanoString 官方 R 包链）

| 阶段 | 做什么 | 工具 |
| :--- | :---: | :---: |
| 读入 | DCC + PKC + 注释表 → 一个 GeoMxSet 对象 | `GeomxTools`（Bioconductor），依赖 `NanoStringNCTools`、`Biobase` |
| Segment QC | 按原始 reads、比对比例、饱和度、阴性对照孔（NTC）计数、细胞核数、面积过滤 AOI | `setSegmentQCFlags()` |
| Probe QC | 剔除全局离群探针（WTA 多数基因单探针，此步对 WTA 作用有限） | `setBioProbeQCFlags()` |
| 汇总 | 探针 → 基因（几何平均） | `aggregateCounts()` |
| 检测限 | <span style="color:magenta">每个 AOI 的 LOQ（Limit of Quantitation）</span> = 负探针的几何均值 × 几何标准差²（官方 vignette 取 2 倍几何 SD，并设下限） | 手算或官方示例代码 |
| 基因过滤 | 保留在一定比例 AOI（常见 5–10%）中<span style="color:magenta">高于 LOQ 的基因</span> | — |
| 归一化 | **Q3**（第三四分位数）为 NanoString 默认；背景扣除、TMM 也常用 | `normalize()` 或 `edgeR` |
| 差异分析 | 见 3.2 | `lmerTest` / `limma` / `dream` |
| 解卷积 | 估计每个 AOI 里各细胞类型占比 | `SpatialDecon`（NanoString） |
| 批次/技术效应 | 按切片、批次做校正 | `standR`（含 RUV4 等） |

### LOQ 详解（上表"检测限"与"基因过滤"两行用到）

**LOQ = Limit of Quantitation（定量限）：一个 AOI 里，信号要高过多少才算"真的测到了"。** 低于它的计数无法和背景噪声区分。

| 问题 | 回答 |
| :--- | :---: |
| 为什么需要 | GeoMx 的计数里混着非特异杂交、测序噪声等**背景**。低表达基因的计数可能全是背景，若不处理，会被当成"表达很低但可比较"而进入差异分析 |
| 背景从哪估计 | **负探针**：靶序列在人类基因组中不存在，它们的计数只可能来自背景。每个 AOI 有一组负探针计数 |
| 怎么算 | 官方 vignette 的写法：`LOQ = 负探针计数的几何均值 × (几何标准差)^2`，即背景均值再上浮约两个（乘性）标准差；并设一个下限值〔具体下限以官方文档为准〕 |
| **每个 AOI 各算一个** | 面积小、细胞少的 AOI 信号弱，**它的 LOQ 相对基因信号更高**，所以同一基因在大 AOI 里高于 LOQ、在小 AOI 里低于 |
| 怎么用 | 对每个基因统计"高于自己所在 AOI 的 LOQ"的 AOI 比例（检出率）；检出率低于阈值（常见 5–10%）的基因整体剔除，只在剩下的基因上做归一化和差异分析 |
| 阈值谁定 | 属于分析者的决定，**要看自己数据的检出率分布再定**，不是固定值；并在报告 Methods 里写明阈值和被过滤的基因数 |

**为什么这是易错点：** 过滤后进入差异分析的基因数（分母）直接决定"差异基因多少"的含义；若某个比较得到"0 个差异基因"，先看有多少基因通过了 LOQ 过滤，再下结论（见 §3.3）。

**类比你熟悉的：** 相当于 bulk RNA-seq 里的 `filterByExpr` 低表达过滤，区别是 GeoMx 有**实测的阴性对照**来估背景，阈值有物理依据，而不是纯按计数量。

官方 vignette 的 segment QC 默认值（我记得：最小 reads 1000、trimmed/stitched/aligned ≥80%、saturation ≥50%、NTC ≤9000 等）**只是起点**，不同组织、不同深度要自己看分布再定——这和你"阈值要有依据"的原则一致。

### 3.2 最重要的统计问题：伪重复（和你在 scRNA 里反复强调的是同一件事）

- **设计通常是嵌套的：** 一个病人 → 多片切片 → 多个 ROI → 每个 ROI 多个 AOI。**AOI 之间不独立。**
- 把 AOI 当独立样本做 t 检验或普通线性模型 ⇒ **p 值虚低**，这是该领域最常见的错误。
- 正确做法两条路：
  1. **线性混合模型（LMM）：** `~ 处理 + (1 | 病人)`，官方 vignette 示例用 `lmerTest`；
  2. **相关性建模：** `limma-voom` 加 `duplicateCorrelation`，或 `variancePartition::dream`；
  3. 或者**把同病人同类型 AOI 聚合成 pseudobulk** 后再做 DESeq2/edgeR（最保守，但损失 AOI 间变异信息）。
- **Phase 1 的特殊性：** 样本量极小（常见每队列几例到十几例），多为**给药前后配对活检** ⇒ 配对设计（病人作为随机/固定效应）；无法做确证性推断，报告口径要写"探索性"。
- 同一基因跨 AOI 的**表达量/测序深度差异很大**（AOI 面积不同、细胞数不同）⇒ 归一化选择直接影响结论，需要看 Q3 与 TMM 是否一致，不一致就要查原因。

### 3.3 其他易错点

| 点 | 风险 |
| :--- | :---: |
| 面积/细胞数不一致的 AOI 之间比较 | 低面积 AOI 的低表达基因落在 LOQ 以下，造成"假阴性区域差异" |
| 负探针数量 | 估计背景要靠它们，QC 前不要先过滤掉 |
| 形态标记定义的 AOI 不是细胞类型"纯品" | PanCK− 区里仍混有肿瘤细胞，解释差异时不要写成"基质细胞表达" |
| 差异基因数 | 先看分母（有多少基因通过 LOQ 过滤），再判"0 个" |
| 随机种子 | 解卷积、批次校正若带随机性，跑两遍对产物做 cmp（你的既有原则） |

## 4. 与你已有技能的对应

| GeoMx 的东西 | 你已有的对应 | 距离 |
| :--- | :---: | :---: |
| AOI 计数矩阵 + 差异表达 | bulk RNA-seq 全套（DESeq2 / edgeR / limma） | 近 |
| 嵌套设计 / 伪重复 | scRNA pseudobulk DE、`spatial` skill 中"观测单位不是细胞" | **近，是强项** |
| 解卷积 | Visium 上做过 Tangram，并发现过 15 个细胞参考集导致解卷积失败（rho=−0.01） | 近 |
| 条形码读入 / 格式转换 | nf-core、自写 pipeline | 近 |
| GeomxTools 的 API | 无 | **需要几天上手** |
| 组织病理/形态学判读 | 无直接对应 | 中，需与病理或转化医学同事配合 |

**结论：** 方法论缺口小，工具链缺口是几天的工作量；真正需要现场补的是"他们的 Phase 1 实验设计"（给药前后？几个队列？AOI 怎么分割？）。

## 5. 本机资产（实测）

- 我对 `spatial_r` 等环境做了一次粗略查找，**没有看到** GeomxTools / NanoStringNCTools / standR / SpatialDecon（**可能是路径没找对，需要你确认**）。
- 要练手可用 NanoString 公开示例数据（`GeoMxWorkflows` Bioconductor 包带 vignette 数据）。这需要安装包（按你的常设授权：先在对话里列出名称/用途/影响，再装；本文不装）。

---

# 第二部分：Spotfire

## 1. 它是什么

**Spotfire**（TIBCO Spotfire，现属 Cloud Software Group）是药企和 CRO 常用的**交互式数据分析与可视化商业软件**，定位类似 Tableau / Power BI，但在制药研发里渗透率高：临床数据、实验结果、化合物数据常以 Spotfire 仪表盘交付给不写代码的科学家。

| 项 | 内容 |
| :--- | :---: |
| 主文件 | `.dxp`（分析文件，含数据、可视化、脚本） |
| 使用者 | 临床/化学/生物同事，**点选过滤**而不是写代码 |
| 数据连接 | 文件、数据库（SQL）、云仓库（如 Snowflake）等 |
| 优势 | 点选联动、过滤、标记（marking）一处选中，多图同步高亮 |

## 2. 与 R / Python 的关系（职位原文要求这三者并用）

| 方式 | 说明 |
| :--- | :---: |
| **Data function（数据函数）** | 在 Spotfire 里写 R / Python 代码，输入输出绑定到 Spotfire 的表或参数；R 通过 **TERR**（TIBCO 自带的 R 运行时，与 CRAN 包兼容度有限）或外部 R，Python 通过 Spotfire 的 Python 数据函数〔版本依赖，需核对〕 |
| **IronPython 脚本** | Spotfire 自己的界面自动化脚本（按钮、参数），不等于数据科学用的 Python |
| **你的做法（常见替代）** | 在 R/Python 里算好，导出表给 Spotfire 做展示；分析复现仍在代码里 |

## 3. 这个职位里 Spotfire 大概用来做什么〔判断〕

- 把 GeoMx 的差异表达表、AOI 元数据、通路得分做成**交互式探索仪表盘**，给"scientific leadership"（科学负责人层）和临床团队自己点着看；
- **不是**核心统计工具，核心统计仍在 R/Python。所以这是**"展示层缺口"，不是"分析能力缺口"**。

## 4. 与你已有技能的对应

| Spotfire 做的事 | 你已有的对应 | 距离 |
| :--- | :---: | :---: |
| 交互式探索结果 | R Shiny（用过吗？待你确认）、Jupyter、静态 HTML | 中 |
| 数据库连接 | 你"SQL 高度熟悉"（母版 `self_reported`） | 近 |
| 交付给非编程同事 | 客户报告、决策表式交付 | 近 |
| Spotfire 软件本身 | 无 | 需要 1–2 周熟悉 |

## 5. 怎么写进投递材料

- **你没用过就不要写成用过。** 可写为：以 R/Python 交付结果，熟悉数据库与交互式展示的概念，可快速迁移到 Spotfire。
- 若你**确实做过 Shiny 或其他仪表盘**，列出来最有说服力；这是问题 2。
- 面试被问时的回答要点：Spotfire 是展示层，统计与可复现性在代码；你重视的是"仪表盘背后的计算可追溯"。

---

# 附：两个缺口的相对大小〔判断〕

| | GeoMx | Spotfire |
| :--- | :---: | :---: |
| 职位原文位置 | 职责第 1 条 + 优先项 | 要求里与 R/Python 并列 |
| 缺口类型 | 平台知识 + 实验设计理解 | 软件熟练度 |
| 对结果质量的影响 | **大**（决定统计方法选择） | 小（展示层） |
| 补课时间〔估计〕 | 几天到一两周 | 一到两周 |
| 你的补强手段 | 伪重复/嵌套设计强项 + 公开示例数据练手 | 说明可迁移 + 若有 Shiny 经验则列出 |

# 专有名词注释

| 名词 | 含义 |
| :--- | :---: |
| **DCC** | Digital Count Conversion 文件，GeoMx 每个 AOI 一个，存探针计数 |
| **PKC** | Probe Kit Configuration，探针定义文件（探针 → 基因映射） |
| **GeoMxSet** | `GeomxTools` 的核心 R 对象（基于 Bioconductor ExpressionSet） |
| **NTC** | No Template Control，无模板对照孔，用来查污染 |
| **LOQ** | Limit of Quantitation，定量限：由负探针估计的每个 AOI 的背景上限，低于它的基因计数视为未检出（详见 §3.1 的 LOQ 详解） |
| **Q3 normalization** | 以每个 AOI 第三四分位数为尺度因子的归一化 |
| **TMM** | Trimmed Mean of M-values，edgeR 的归一化方法 |
| **LMM** | Linear Mixed Model，线性混合效应模型 |
| **duplicateCorrelation** | limma 里估计同一病人重复测量之间相关性的函数 |
| **dream** | `variancePartition` 包里的混合模型差异表达方法（基于 limma） |
| **TERR** | TIBCO Enterprise Runtime for R，Spotfire 自带的 R 运行时 |
| **Data function** | Spotfire 中可调用 R/Python 代码的计算单元 |
| **IronPython** | 运行在 .NET 上的 Python 实现，Spotfire 用它写界面脚本 |
| **Shiny** | R 的交互式网页应用框架 |
| **pseudobulk** | 把同一样本、同一类型的观测聚合成一个"伪 bulk"样本再做差异分析 |
