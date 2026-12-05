# 单细胞与空间转录组软件速览：作者、特点、用途

> 读者：用户本人（内部参考，中级以上）。日期：2026-12-04。
> **来源说明**：作者和发表年份中，Scanpy、Squidpy、Tangram、RCTD、nnSVG、Voyager、Seurat v5、anndata 已用 Crossref 核对了作者列表；
> 其余（Harmony、scVI、CellTypist、DESeq2 等）来自我的背景知识，**未联网核对**，引用前请查原文。
> "本机实测"一栏来自 proj37（Visium 心脏 pilot）的记录，不是通用结论。

## 一句话选型

| 要做的事 | 首选 | 备选 / 说明 |
| :--- | :---: | :---: |
| 单细胞主线（QC → 聚类 → 注释） | **Scanpy**（Python，scverse） | Seurat（R）：同类，选哪个取决于下游工具链 |
| 批次整合 | scVI / Harmony | BBKNN；**先判断是否真需要整合** |
| 细胞类型注释 | CellTypist（Python）/ SingleR（R） | Seurat 用户可用 Azimuth |
| 条件间差异表达（DE） | **pseudobulk + DESeq2 / edgeR** | 不要对单细胞直接做 Wilcoxon 当作条件比较 |
| 空间数据的基础操作与空间统计（Python） | **Squidpy** | 与 Scanpy 共用 AnnData |
| 空间数据的基础操作与空间统计（R） | **Voyager** | 基于 Bioconductor |
| 空间可变基因（SVG） | Moran's I（基线）+ nnSVG | 两者要对照着看 |
| 空间去卷积 | Tangram / RCTD | 参考集细胞数不够时 RCTD 会拒跑 |
| 局部空间统计（热点 / 离群） | LISA（Local Indicators of Spatial Association） | Voyager 内置；Python 用 PySAL |

---

## 1. 框架层

### 1.1 Scanpy 与 scverse（Python）

| 项目 | 内容 |
| :--- | :--- |
| 作者 | F. Alexander Wolf、Philipp Angerer、Fabian J. Theis（Theis 实验室，Helmholtz Munich） |
| 发表 | Genome Biology，2018（Crossref 记录预印本为 2017） |
| 语言与数据结构 | Python；核心数据结构是 **AnnData**（Annotated Data，Virshup、Rybakov、Theis、Bertrand、Angerer、Wolf 等，2021 年论文） |
| 特点 | 轻量、可扩展到百万细胞量级；与 NumPy、SciPy、scikit-learn、PyTorch 生态无缝衔接；一切对象都是 AnnData，工具之间交换成本低 |
| 主要功能 | QC、归一化、高变基因（HVG）、PCA、邻接图、UMAP、Leiden 聚类、`rank_genes_groups`（差异基因）、PAGA 轨迹 |

**scverse** 是围绕 AnnData 形成的社区组织，把 Scanpy、Squidpy、scvi-tools、muon（多模态）、
scirpy（免疫受体）、spatialdata 等包放在统一约定下维护。**它不是一个软件，是一套互通的约定和包集合。**

**使用提醒**：`rank_genes_groups` 默认的是"簇 vs 其余"的细胞级检验，适合找 marker，
**不适合做"条件 A vs 条件 B"的样本间比较**（见第 3 节 pseudobulk）。

### 1.2 Seurat（R）

| 项目 | 内容 |
| :--- | :--- |
| 作者 | Rahul Satija 实验室（New York Genome Center / 纽约大学）。第一篇 Seurat（2015）与 Aviv Regev 实验室合作 |
| 近期里程碑 | v3（Stuart 等，Cell 2019，anchor 整合）；v4（Hao 等，Cell 2021，多模态 WNN）；v5（Hao 等，Nature Biotechnology 2024，预印本 2022，字典学习整合与 sketch 采样） |
| 语言 | R |
| 特点 | 功能一体化、文档与教程极其完整；R 用户的事实标准；整合（CCA、RPCA、Harmony 接口）、参考映射（Azimuth）、多模态（CITE-seq）、空间（Visium、Xenium 等）都在同一对象里 |
| 与 Scanpy 的关系 | **功能高度重叠，不是互补**。选哪个主要看你团队的语言和下游包（Bioconductor 还是 Python 生态） |

**使用提醒**：Seurat 默认对象是单一矩阵加元数据，pseudobulk DE 需要自己 `AggregateExpression` 后交给 DESeq2/edgeR，
不要直接用 `FindMarkers` 做条件间比较。

---

## 2. 分析环节工具（代表项，不是穷尽）

### 2.1 批次整合（integration）

| 工具 | 作者 / 来源 | 思路 | 备注 |
| :--- | :--- | :---: | :--- |
| Harmony | Korsunsky、Raychaudhuri 等（Nat Methods 2019） | 在 PCA 空间迭代校正 | 快，Scanpy 和 Seurat 都有接口 |
| scVI | Lopez、Yosef 等（Nat Methods 2018） | 变分自编码器，建模计数 | 在 scvi-tools 中；需要 GPU 更方便 |
| BBKNN | Polański 等（Teichmann 实验室，Bioinformatics 2020） | 批次平衡的 k 近邻图 | 只改图，不改表达矩阵 |

**共同提醒**：整合会抹平差异，**包括你想保留的生物学差异**。整合前先确认批次与处理因素是否混杂；
整合后的校正矩阵**不应用于 DE**，DE 回到原始 count。

### 2.2 细胞类型注释（annotation）

| 工具 | 作者 / 来源 | 思路 |
| :--- | :--- | :---: |
| CellTypist | Teichmann 实验室（Science 2022） | 预训练逻辑回归模型，Python |
| SingleR | Aran、Bhattacharya 等（Nat Immunol 2019） | 与参考表达谱做相关，R / Bioconductor |
| Azimuth | Satija 实验室 | 把查询数据映射到 Seurat 参考，网页与 R |

**共同提醒**：自动注释的上限是参考集的覆盖范围；参考里没有的细胞类型会被强行归到最近的类。

### 2.3 Pseudobulk 差异表达（differential expression，DE）

| 工具 | 作者 / 来源 | 备注 |
| :--- | :--- | :--- |
| DESeq2 | Love、Huber、Anders（Genome Biology 2014） | 对样本聚合后的 count 做负二项 GLM |
| edgeR | Robinson、McCarthy、Smyth | 同类 |
| muscat | Crowell、Robinson 等（Nat Commun 2020） | 为多样本多条件单细胞设计，封装了 pseudobulk 流程 |
| decoupler | Badia-i-Mompel、Saez-Rodriguez 等 | 通路、转录因子活性推断；做 GSEA 时注意 `seed` 取值 |

**为什么必须 pseudobulk**：同一个体的细胞不是独立重复。把细胞当重复做检验会产生大量假阳性
（**pseudoreplication**，伪重复）。把每个样本、每个细胞类型的 count 聚合成一个"伪 bulk"样本，
再用样本数作为自由度，才符合实验设计。文献可见 Squair 等（Nat Commun 2021）的系统评估。

---

## 3. 空间转录组（Visium）

### 3.1 平台背景

**Visium**（10x Genomics）：在载玻片上固定排布捕获探针的 spot（直径 55 µm，中心距 100 µm，约 5000 个），
每个 spot 捕获周围多个细胞的 mRNA。**一个 spot 通常含多个细胞，因此观测单位不是细胞。**
技术前身是 Ståhl 等（Science 2016，Lundeberg 实验室）的 Spatial Transcriptomics，后被 10x Genomics 收购并商业化。

**组织感知的质控（tissue-aware QC）**：不同组织的线粒体比例、基因数基线差异大，
**不能把 scRNA 的阈值照搬到空间数据**（例如心脏的线粒体比例本来就高）。

### 3.2 Squidpy（Python）

| 项目 | 内容 |
| :--- | :--- |
| 作者 | Giovanni Palla、Hannah Spitzer、…、Fabian J. Theis（Theis 实验室，共 13 位作者） |
| 发表 | Nature Methods，2022 |
| 特点 | 建立在 Scanpy / AnnData 之上，**把空间坐标当作一等公民**：空间邻接图、邻域富集（neighborhood enrichment）、共现分析、Ripley 函数、Moran's I / Geary's C、图像特征提取 |
| 支持平台 | Visium、MERFISH、Xenium、CosMx 等 |

### 3.3 Voyager（R）

文中有人写作"Voyage"，软件名是 **Voyager**。

| 项目 | 内容 |
| :--- | :--- |
| 作者 | Lambda Moses、Lior Pachter（Caltech）等 9 位作者 |
| 发表 | 2023（Crossref 未给出期刊名，**发表状态未核对，可能仍是预印本**） |
| 特点 | Bioconductor 包，基于 **SpatialFeatureExperiment（SFE）**，把空间位置当作 `sf` 几何对象；借用地理统计学（geospatial statistics）的成熟方法：Moran's I、Geary's C、变异函数（variogram）、**LISA**、MULTISPATI PCA |
| 定位 | **Squidpy 在 R / Bioconductor 世界的对应物**，但更偏向经典空间统计 |

### 3.4 空间可变基因（SVG）

**SVG**（spatially variable gene）：表达量随空间位置系统性变化的基因，而非随机分布。

| 方法 | 作者 / 来源 | 原理 | 备注 |
| :--- | :--- | :---: | :--- |
| **Moran's I** | Patrick A. P. Moran（Biometrika，1950） | 空间自相关：相邻位置表达是否相似；-1 到 1 | 经典、计算快；Squidpy 与 Voyager 都内置；**作为基线必配** |
| **nnSVG** | Lukas Weber、Abhirup Datta、Stephanie Hicks 等（Nature Communications，2023，预印本 2022） | 每个基因用**最近邻高斯过程（nearest-neighbor Gaussian process）**拟合，似然比检验判断空间项是否显著 | R / Bioconductor；线性扩展到大量 spot；可加协变量；基于 Saha 与 Datta 的 BRISC 算法 |

**使用提醒**：本机 proj37（Visium 心脏）中 nnSVG 与 Moran's I 基线的基因排序 Spearman 相关约 0.91，
nnSVG 没有明显优于基线。**新方法要和 Moran's I 基线对照，不对照就无法判断它带来了什么。**

### 3.5 空间去卷积（deconvolution）

**目标**：估计每个 spot 里各细胞类型的比例或数量，需要一个单细胞参考。

| 方法 | 作者 / 来源 | 原理 | 注意 |
| :--- | :--- | :---: | :--- |
| **Tangram** | Tommaso Biancalani、Gabriele Scalia、…、Evan Macosko、Aviv Regev（Genentech / Broad，Nature Methods 2021） | 优化一个"细胞 → 空间位置"的映射矩阵，使映射后的表达与空间数据相符，再按细胞类型汇总 | PyTorch；**依赖训练基因（training genes）的选择**；有随机性，需固定随机种子 |
| **RCTD**（Robust Cell Type Decomposition） | Dylan Cable、…、Rafael Irizarry（Nature Biotechnology 2022） | 概率模型，显式建模平台效应；doublet / full / multi 三种模式 | R 的 `spacexr` 包；**对参考中每类细胞数有下限**（默认每类至少 25 个细胞） |

**本机 proj37 实测提醒**：
- 参考只有 15 个细胞的类型时，RCTD 直接拒跑，Tangram 照常运行但结果不可靠，**"能跑"不等于"可用"**。
- Tangram 在 `seed=0` 时实测**没有真正播种**，比例差可达 0.29；设置随机种子后要重复运行两遍对比产物。
- 去卷积后用独立来源互证（如标志基因的空间表达）是必须的：proj37 里有一个类型的去卷积结果与独立证据的相关为 -0.01。

### 3.6 局部空间统计：LISA

**LISA**（Local Indicators of Spatial Association，局部空间关联指标）：Luc Anselin 于 1995 年提出
（Geographical Analysis）。**全局 Moran's I 只给一个数字回答"有没有空间聚集"；LISA 给每个位置一个值，
回答"聚集发生在哪里"**，并把位置分成高-高（热点）、低-低（冷点）、高-低和低-高（空间离群）。

- R：Voyager 内置，底层是 `spdep`（Roger Bivand 等）。
- Python：用 **PySAL** 家族的 `esda`（Anselin、Sergio Rey 等）；Squidpy 本身只提供全局统计。

**使用提醒**：LISA 对每个位置做多重检验，**需要校正（FDR 等）**，否则会有大量假热点。

---

## 4. 关系图与建议用法

```
         AnnData / Scanpy / scverse (Python)               Seurat / Bioconductor (R)
单细胞:   QC → HVG → PCA → 整合 → 聚类 → 注释              QC → ... → 整合 → 聚类 → 注释
                    └──────────────┬──────────────┘
                            pseudobulk → DESeq2 / edgeR
空间:     Squidpy: 邻接图、Moran's I、邻域富集              Voyager: Moran's I、LISA、variogram
          去卷积: Tangram (Python)                          去卷积: RCTD (R)
          SVG: Moran's I 基线 + nnSVG (R)
```

**本机分工（来自 spatial skill）**：Python 做工程主线，R 做统计与绘图（pseudobulk DE、空间统计），
两侧之间用文件传递，不用 `rpy2`。

## 5. 待核对清单

| 项目 | 状态 |
| :--- | :---: |
| Scanpy、Squidpy、Tangram、RCTD、nnSVG、Voyager、Seurat v5、anndata 的作者与年份 | 已用 Crossref 核对 |
| Voyager 的正式发表状态 | **未确认** |
| Harmony、scVI、BBKNN、CellTypist、SingleR、DESeq2、edgeR、muscat、decoupler 的作者与年份 | 背景知识，**未核对** |
| Visium 规格（55 µm、100 µm、约 5000 spot） | 背景知识，未对照 10x 文档 |
| RCTD 默认每类 25 个细胞 | 背景知识，未对照 `spacexr` 文档 |
| LISA 出处、Moran's I 出处、scverse 组织性质 | 背景知识，未核对 |
