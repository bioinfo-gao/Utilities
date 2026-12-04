# Protein Structure Informatics（蛋白质结构信息学）教程

> 写作日期：2026-12-04　｜　预计阅读 + 动手：约 60 分钟（阅读 40 分钟 + 代码 20 分钟）
> 读者：熟悉 RNA-seq / WGS / 单细胞、Python 为主力语言，但没有系统学过结构生物学的生信研究者
> 术语约定：英文为主，首次出现给通用中文译名。
> **时效性声明**：工具版本与数据库规模以 2026 年中为准；文中代码片段**本文写作时未在本机实际运行**，第一次用时请先跑一遍再依赖。

---

## 0. 一页结论

1. **结构预测已经"商品化"**：AlphaFold2（2021）之后，单链蛋白的 backbone（主链）结构对多数可折叠结构域已接近实验精度；
   **AlphaFold Database（AFDB）** 覆盖 2 亿+ UniProt 序列，**大多数时候不需要自己预测，直接下载**。
2. **真正的技能是"判断结构可不可信、哪一部分可信"**：读懂 **pLDDT**（每残基置信度）和 **PAE**（残基对之间的相对位置误差）。
   pLDDT < 50 的区域通常是 **IDR（intrinsically disordered region，内在无序区）**，不是"预测失败"，也**不能当作结构用**。
3. **复合物与小分子**是现在的前沿：AlphaFold3（2024）、Boltz-1/2、Chai-1、RoseTTAFold All-Atom 能预测蛋白–蛋白、蛋白–核酸、
   蛋白–配体复合物；看 **ipTM**（界面置信度）而不是 pTM。**蛋白–配体 pose（结合构象）预测仍需物理合理性检查**（PoseBusters）。
4. **结构比较与搜索**：**TM-score**（与长度无关，> 0.5 ≈ 同一 fold 折叠类型）比 RMSD 更适合判断相似性；
   **Foldseek** 让"全库结构搜索"变得和 BLAST 一样快。
5. **对生信研究者最实用的三个场景**：
   ① 把 variant（变异）映射到结构上判断影响（结合 **AlphaMissense**）；
   ② 用 domain/fold 注释未知功能的基因（Foldseek 搜 AFDB）；
   ③ 为 CRISPR/蛋白工程设计找功能区、界面、无序区。

---

## 1. 基础概念：蛋白质结构的四个层级

| 层级 | 英文 | 内容 | 信息学表示 |
| :--- | :---: | :---: | :---: |
| 一级结构 | Primary structure | 氨基酸序列 | FASTA |
| 二级结构 | Secondary structure | α-helix（α 螺旋）、β-strand/sheet（β 链/折叠片）、loop/coil（环区） | DSSP 字符串（H、E、C 等 8 类） |
| 三级结构 | Tertiary structure | 单链的三维折叠 | 原子坐标（PDB/mmCIF） |
| 四级结构 | Quaternary structure | 多条链组装的复合物 | 多链坐标、biological assembly（生物组装体） |

### 1.1 几个必须知道的结构概念

- **Domain（结构域）**：能独立折叠的结构单元，常 50–250 aa；一个蛋白可有多个 domain，由 linker（连接区）相连。
- **Fold（折叠类型）**：二级结构元件的空间排布拓扑，进化上比序列保守得多——**序列相似性 < 20%（"twilight zone"，暗区）时结构仍可能高度相似**。
  这就是结构搜索能找到 BLAST 找不到的远源同源物（remote homolog）的原因。
- **Backbone dihedral angles（主链二面角）φ/ψ**：决定主链构象；**Ramachandran plot（拉氏图）** 显示允许区域，是结构质量检查的基础。
- **Side chain rotamer（侧链旋转异构体）**：侧链的离散常见构象。
- **SASA（solvent-accessible surface area，溶剂可及表面积）**：残基暴露在表面还是埋在核心（buried，埋藏）——
  核心残基突变通常破坏折叠稳定性，表面残基突变更可能影响相互作用。
- **IDR / IDP（intrinsically disordered region / protein，内在无序区/蛋白）**：生理状态下没有固定结构，人类蛋白组约 30% 残基属于此类，
  常参与信号、转录调控、**phase separation（液–液相分离）**。

---

## 2. 实验结构测定方法：数据从哪里来

| 方法 | 英文 | 分辨率指标 | 优势 | 局限 |
| :--- | :---: | :---: | :---: | :---: |
| X 射线晶体学 | X-ray crystallography | Resolution（Å）、R-work/R-free | 高分辨率（常 1.5–3 Å），历史最多 | 需要结晶；晶体堆积可能扭曲柔性区 |
| 冷冻电镜 | Cryo-EM（cryo-electron microscopy） | Resolution（FSC 0.143 判据） | 大复合物、膜蛋白、无需结晶；**2020 年后增长最快** | 小蛋白（< 50 kDa）困难；局部分辨率不均 |
| 核磁共振 | NMR（nuclear magnetic resonance） | 无单一分辨率，给构象系综（ensemble） | 溶液态动态信息 | 仅限小蛋白 |
| 其他 | SAXS、cross-linking MS（XL-MS，交联质谱）、HDX-MS（氢氘交换质谱） | 低分辨率/约束 | 整合建模的约束 | 不给原子坐标 |

**读实验结构时必须看的质量参数**：

- **Resolution（分辨率）**：< 2.0 Å 可以看清侧链和水分子；2.5–3.5 Å 侧链位置有不确定性；> 4 Å 只能确定主链走向。
- **R-free**：交叉验证误差，一般应 < 0.25–0.30，与 R-work 差值不宜 > 0.05。
- **B-factor（温度因子 / 原子位移参数）**：原子位置的不确定性/柔性。**注意：AlphaFold 文件把 pLDDT 写在 B-factor 列里**，两者含义相反
  （B-factor 高 = 不确定；pLDDT 高 = 可信）。
- **Missing residues（缺失残基）**：电子密度看不清的区域在文件里直接没有——不是"那里没有氨基酸"。
- **Biological assembly vs asymmetric unit（生物组装体 vs 不对称单元）**：晶体的不对称单元不一定是生理寡聚态。

---

## 3. 数据库与文件格式

### 3.1 核心数据库

| 数据库 | 内容 | 用途 |
| :--- | :---: | :---: |
| **PDB / wwPDB**（RCSB PDB、PDBe、PDBj） | 实验结构，约 23 万+ 条 | 实验结构的唯一权威来源 |
| **AlphaFold DB（AFDB）** | 2 亿+ AlphaFold2 预测模型（EMBL-EBI 托管） | 绝大多数 UniProt 序列的预测结构 |
| **ESM Metagenomic Atlas** | 6 亿+ 宏基因组蛋白 ESMFold 预测 | 暗物质蛋白、微生物组 |
| **UniProt** | 序列 + 功能注释 + 结构交叉引用 | 一切的 ID 枢纽（accession，如 P05067） |
| **SIFTS** | PDB 残基 ↔ UniProt 残基编号映射 | **编号对齐必用**（见 §7 陷阱） |
| **CATH / SCOP / ECOD** | 结构域的层级分类（Class–Architecture–Topology–Homology） | Fold 级功能推断 |
| **Pfam / InterPro** | 序列家族与结构域 | 与结构分类互补 |
| **ModelArchive** | 社区预测模型 | 计算模型的存档 |
| **PDBe-KB** | 聚合的功能注释（配体位点、变异、相互作用） | 结构注释一站式 |
| **BioLiP / PDBbind** | 蛋白–配体结合位点与亲和力 | 配体/药物分析 |

### 3.2 文件格式

| 格式 | 说明 | 何时用 |
| :--- | :---: | :---: |
| **PDB（.pdb）** | 固定列宽文本，历史格式 | 小结构、老工具；**限制：≤ 99,999 原子、链 ID 1 个字符** ⇒ 大复合物放不下 |
| **mmCIF / PDBx（.cif）** | 键值 + 表格的可扩展格式，**wwPDB 自 2014 年起的标准** | **默认首选**；AF3/Boltz 输出均为 mmCIF |
| BinaryCIF（.bcif） | mmCIF 的二进制压缩版 | 网页可视化（Mol*） |
| MMTF | 已被弃用（2024） | 不要再用 |

PDB 格式的 ATOM 行示例（理解列含义就够了）：

```
ATOM      1  N   MET A   1      27.340  24.430   2.614  1.00 35.21           N
       序号 原子名 残基 链 残基号   x       y       z    occupancy B-factor   元素
```

---

## 4. 结构预测：从同源建模到 AlphaFold3

### 4.1 演进

| 时期 | 方法 | 原理 |
| :--- | :---: | :---: |
| 1990s– | **Homology modeling（同源建模）**：MODELLER、SWISS-MODEL | 找到序列相似（> 30%）的已知结构做模板 |
| 2000s– | Threading / fold recognition（穿线法）、Rosetta 片段组装 | 低相似性模板识别 + 能量函数 |
| 2018–2020 | 残基接触/距离预测（coevolution，共进化，来自 MSA） | 进化中协同突变的残基对在空间上接近 |
| **2020–2021** | **AlphaFold2**（DeepMind）、RoseTTAFold（Baker 实验室） | Evoformer 处理 MSA + 残基对表示 → 结构模块直接输出坐标；CASP14 中位 GDT ≈ 92 |
| 2022 | **ESMFold**（Meta） | 只用 **protein language model（PLM，蛋白语言模型）ESM-2**，**不需要 MSA**，快一到两个数量级，精度略低 |
| 2021–2023 | AlphaFold-Multimer、ColabFold | 复合物；ColabFold 用 MMseqs2 快速建 MSA，免费可用 |
| **2024** | **AlphaFold3**（Abramson et al., Nature 2024）、RoseTTAFold All-Atom | **diffusion（扩散模型）** 结构模块，统一预测蛋白、DNA/RNA、配体、离子、修饰 |
| 2024–2025 | **开源 AF3 级模型**：Boltz-1（MIT，2024）、**Boltz-2**（2025，增加结合亲和力预测）、Chai-1、Protenix（字节跳动）、HelixFold3（百度） | 宽松许可证，可商用（各自许可证不同，用前看清） |

> **AlphaFold3 许可证**：代码 2024-11 开源，但**模型权重需申请、仅限非商业学术用途**，输出也有使用限制。
> **对公司（如我方）而言，商业项目优先考虑 Boltz / Chai-1 / Protenix 等许可证宽松的模型**，具体条款使用前务必核实。

### 4.2 AlphaFold2 的核心直觉（不需要会推导）

1. **MSA（multiple sequence alignment，多序列比对）是关键输入**：同源序列越多越深，预测越准；
   孤儿蛋白（orphan protein，无同源序列）、抗体 CDR 环、快速进化的病毒蛋白往往较差。
2. **Templates（模板）** 帮助但非必需。
3. **Recycling（循环迭代）**：输出反馈回输入多轮精修。
4. 它学的是"**PDB 里存在的结构分布**"——对**构象变化、突变的稳定性效应、无序区的动态**，预测**不可靠**。
   AF2 **不能**可靠地预测单点突变如何改变结构（常输出与野生型几乎相同的结构）。

### 4.3 置信度指标——最重要的一节

| 指标 | 全称 | 范围 | 含义 | 判读 |
| :--- | :---: | :---: | :---: | :---: |
| **pLDDT** | predicted local Distance Difference Test，预测的局部距离差异检验 | 0–100（每残基） | 局部结构（该残基周围原子的相对位置）可信度 | **> 90 非常高**（侧链也可信）；**70–90 可信**（主链）；**50–70 低**；**< 50 很低，常为无序区** |
| **PAE** | Predicted Aligned Error，预测对齐误差 | 0–~30 Å（残基对矩阵 i×j） | 以残基 i 对齐时，残基 j 的位置误差 | **判断两个 domain 的相对朝向是否可信**：两个结构域之间的 PAE 块很高 ⇒ 每个结构域本身可信，但它们的相对位置不可信 |
| **pTM** | predicted TM-score，预测 TM 分数 | 0–1 | 整体折叠可信度 | > 0.5 整体折叠大概率正确 |
| **ipTM** | interface pTM，界面 pTM | 0–1 | **复合物界面**可信度 | **> 0.8 高可信；0.6–0.8 灰区；< 0.6 很可能错误**（经验阈值） |
| ranking score（AF3） | 0.8·ipTM + 0.2·pTM + 无序/冲突惩罚 | — | 多个样本排序 | 用于选 top 模型 |

**判读要点**：
- 高 pLDDT + 高 domain 间 PAE = "**domain 各自对，拼起来的位置不确定**"——这在多结构域蛋白中极常见，
  **不要据此测量 domain 之间的距离**。
- 低 pLDDT 区域在 AFDB 模型里通常画成**伸展的"意大利面条"状环**——这是**无序的标志**，不是真实构象。
  有研究把 AF2 的低 pLDDT 当作无序预测器，效果优于很多专门工具。
- **不要只看彩色漂亮的 cartoon 图**。永远同时打开 PAE 图。

### 4.4 何时自己跑预测

| 需求 | 推荐 |
| :--- | :---: |
| 单个人类/模式生物蛋白、野生型 | **直接下载 AFDB**，不用跑 |
| 不在 AFDB 的序列（新物种、融合蛋白、构建体） | ColabFold 或本地 ESMFold（快速） |
| 蛋白–蛋白复合物 | AF-Multimer（ColabFold）、AF3 server（非商业）、Boltz / Chai-1 |
| 蛋白–小分子 / 核酸 / 修饰 | AF3 server、Boltz-2、Chai-1、Protenix |
| 构象系综、动态 | 分子动力学（MD）；或 MSA subsampling（MSA 子采样）技巧（AF-Cluster 等，探索性） |

> **本机硬件提醒**：本机 GPU 显存约 3 GB（在 scRNA 工作里已实测），**不足以本地跑 AF2/AF3/Boltz 完整推理**；
> 小蛋白的 ESMFold 也可能显存不足。实际可行：AFDB 下载、AF3 Server（网页，非商业）、ColabFold 在线 notebook、
> 或租用云 GPU。CPU 可跑的部分：结构解析、比较（TM-align、Foldseek）、SASA、DSSP、可视化。

---

## 5. 结构比较与搜索

### 5.1 相似性指标

| 指标 | 全称 | 范围 | 特点 |
| :--- | :---: | :---: | :---: |
| **RMSD** | Root-Mean-Square Deviation，均方根偏差 | 0–∞ Å | 叠合后对应原子距离的均方根；**对长度和局部离群值极敏感**——一个柔性尾巴就能让 RMSD 很大 |
| **TM-score** | Template Modeling score | 0–1 | 按长度归一化，对局部误差不敏感；**> 0.5 ≈ 同一 fold，< 0.17 ≈ 随机** |
| **GDT_TS** | Global Distance Test – Total Score | 0–100 | CASP 主指标：不同距离阈值（1/2/4/8 Å）内残基比例的平均 |
| **lDDT** | local Distance Difference Test | 0–1（或 0–100） | **无需叠合（superposition-free）**，评估局部原子间距离保持程度；pLDDT 就是在预测它 |
| **DockQ** | — | 0–1 | 复合物界面质量（CAPRI 标准）：> 0.23 可接受、> 0.49 中等、> 0.8 高 |

### 5.2 比较与搜索工具

| 工具 | 用途 | 特点 |
| :--- | :---: | :---: |
| **TM-align / US-align** | 两结构两两比对 | 标准工具；US-align 支持复合物和核酸 |
| **DALI** | 结构比对与库搜索 | 经典、灵敏，较慢 |
| **Foldseek**（Steinegger 实验室） | **大规模结构搜索** | 把 3D 结构编码成 **3Di 结构字母表**后用 MMseqs2 搜索，比 DALI 快 4–5 个数量级；可搜 AFDB 全库 |
| Foldseek-Multimer | 复合物搜索 | — |
| MMseqs2 | 序列搜索/聚类 | ColabFold 的 MSA 引擎 |

> **典型应用**：一个转录组里差异表达的"uncharacterized protein（未表征蛋白）"，BLAST 没有可注释的同源物 →
> 下载其 AFDB 模型 → Foldseek 搜 PDB/AFDB → 找到 TM-score > 0.6 的已知功能 fold → 得到**功能假设**（仍需实验验证）。

---

## 6. 结构注释与功能分析

| 分析 | 工具 | 输出 | 应用 |
| :--- | :---: | :---: | :---: |
| 二级结构指派 | **DSSP**（mkdssp）、Stride | 每残基 H/E/C 等 | 二级结构组成、预测验证 |
| 溶剂可及性 | FreeSASA、DSSP、Biopython ShrakeRupley | 每残基 SASA，相对可及性（RSA） | buried vs exposed，变异解读 |
| 口袋/结合位点 | **fpocket**、**P2Rank** | 候选口袋及可成药性评分 | 药物发现起点 |
| 界面分析 | PDBe PISA、PRODIGY | 界面残基、埋藏面积、结合自由能估计 | 复合物稳定性 |
| 静电 | APBS、PDB2PQR | 表面电势 | 核酸结合面（正电） |
| 结构质量 | MolProbity、PROCHECK | clashscore、Ramachandran outliers（拉氏图异常点） | 模型/实验结构的质量控制 |
| 配体 pose 合理性 | **PoseBusters** | 键长、键角、立体化学、空间冲突检查 | **AI 对接/共折叠模型的必要检查** |

### 6.1 Variant effect（变异效应）结构解读——生信最常用场景

1. **AlphaMissense**（2023）：基于 AF 的错义变异致病性预测，提供人类蛋白组**全部约 7,100 万种可能单氨基酸替换**的预计算分数
   （likely benign / ambiguous / likely pathogenic）。**是 ACMG 证据中的"计算证据"（PP3/BP4），不能单独定论**。
2. 其他：**ESM-1v / ESM-2** 零样本（zero-shot）似然比打分、EVE（进化模型）、**REVEL**、CADD（非结构）。
3. **结构层面的解读框架**：

| 变异位置 | 可能机制 | 检查 |
| :--- | :---: | :---: |
| 埋藏核心（RSA < 20%）、高 pLDDT | 破坏折叠稳定性 | ΔΔG 预测（FoldX、Rosetta ddg、ThermoMPNN） |
| 蛋白–蛋白/DNA 界面 | 破坏相互作用 | 是否在已知复合物界面 |
| 活性位点/配体口袋 | 功能丧失 | 与催化残基距离 |
| 低 pLDDT 无序区 | 可能影响短线性基序（SLiM）、修饰位点、相分离 | 结构预测基本无法解读，**转用序列/进化证据** |
| 表面、远离功能区 | 多数可耐受 | 但可能影响未知相互作用，不能排除 |

---

## 7. 实战陷阱（静默出错清单）

这些错误**不会报错**，但会让分析结论错误：

1. **残基编号不一致**：PDB 文件的残基号是作者编号（author numbering），可能有偏移、插入码（insertion code，如 100A）、
   从信号肽切除后开始编号；UniProt 编号是全长前体。**把 HGVS 变异（p.R136S）映射到 PDB 必须走 SIFTS 映射**，不能直接用残基号。
   （AFDB 模型的编号与 UniProt canonical isoform 一致——但**只对 canonical isoform 成立**，变异注释若基于其他转录本会错位。）
2. **Isoform 不一致**：基因组注释用的转录本（如 Ensembl MANE Select）与 UniProt canonical 可能不同。先核对序列长度和序列本身。
3. **pLDDT 存在 B-factor 列**：把 AF 模型当晶体结构、用"B-factor 高 = 柔性"的逻辑去读，结论正好相反。
4. **把低 pLDDT 区域的坐标当真**：在无序区计算距离、口袋、界面，全部无意义。
5. **AFDB 片段化**：长蛋白（> 2,700 aa，如 TTN）在 AFDB 中被切成重叠片段（F1、F2…），片段之间的相对位置不存在。
6. **altloc（alternate location，替代构象）**：晶体结构中同一原子有多个构象（A/B），解析时只取一个会默默丢掉另一个；
   有的解析器默认取 occupancy 最高者，有的取第一个。
7. **HETATM 与修饰残基**：MSE（硒代甲硫氨酸）等修饰残基记作 HETATM，按 ATOM 过滤时会**默默丢掉这些残基**，造成序列缺口。
8. **多模型（MODEL）文件**：NMR 结构有几十个 model，默认只读第一个。
9. **AF 不懂突变**：用 AF 分别预测野生型与突变体，看到"结构几乎相同"——**不能据此得出"突变不影响结构"的结论**。
10. **复合物预测的"幻觉界面"**：两个本不相互作用的蛋白也会被摆在一起；**以 ipTM 和界面 PAE 判断**，不以"看起来贴在一起"判断。

---

## 8. 动手：Python 最小工作流（约 20 分钟）

### 8.1 环境

```bash
# 新建专用环境（不要往 regular_bioinfo 里塞结构工具，避免依赖冲突）
mamba create -n protstruct -c conda-forge -c bioconda \
    python=3.11 biopython gemmi requests numpy pandas matplotlib \
    foldseek tmalign dssp freesasa -y
mamba activate protstruct
# 可视化（Jupyter 内）
pip install py3Dmol
```

> 本机是否已有这些包未检查；如需在本机建环境，按"安装须先告知"规则执行。

### 8.2 从 AFDB 下载模型（以 APP，UniProt P05067 为例）

```python
import requests, pathlib

acc = "P05067"   # APP；换成任意 UniProt accession
out = pathlib.Path("afdb"); out.mkdir(exist_ok=True)

# 用官方 API 拿到当前版本的文件链接（不要硬编码 _v4 之类的版本号，AFDB 会升级）
meta = requests.get(f"https://alphafold.ebi.ac.uk/api/prediction/{acc}", timeout=30).json()[0]
for key in ("cifUrl", "paeDocUrl"):
    url = meta[key]
    (out / url.split("/")[-1]).write_bytes(requests.get(url, timeout=60).content)
    print("downloaded", url.split("/")[-1])
```

### 8.3 读取 pLDDT 并划分可信区域

```python
import gemmi, numpy as np, pandas as pd

cif = next(pathlib.Path("afdb").glob("*model*.cif"))
st = gemmi.read_structure(str(cif))
chain = st[0][0]                       # model 0, chain A

rows = [(res.seqid.num, res.name, res[0].b_iso) for res in chain]   # AF 把 pLDDT 写在 B-factor 列
df = pd.DataFrame(rows, columns=["resnum", "resname", "pLDDT"])
df["confidence"] = pd.cut(df.pLDDT, [0, 50, 70, 90, 100],
                          labels=["very_low", "low", "confident", "very_high"])
print(df.confidence.value_counts().sort_index())
assert len(df) == len(meta["uniprotSequence"]) if "uniprotSequence" in meta else True  # 长度与 UniProt 一致性检查
```

### 8.4 画 PAE 矩阵

```python
import json, matplotlib.pyplot as plt

pae_file = next(pathlib.Path("afdb").glob("*predicted_aligned_error*.json"))
pae = np.array(json.load(open(pae_file))[0]["predicted_aligned_error"])

fig, ax = plt.subplots(figsize=(5, 4.5))
im = ax.imshow(pae, cmap="Greens_r", vmin=0, vmax=30)
ax.set_xlabel("Aligned residue"); ax.set_ylabel("Scored residue")
fig.colorbar(im, label="Expected position error (Å)")
fig.savefig("pae.pdf")
```

**读图**：对角线上深绿色方块 = 各自可信的 domain；方块之间浅色 = domain 相对朝向不可信。

### 8.5 SASA 与二级结构（Biopython）

```python
from Bio.PDB import MMCIFParser
from Bio.PDB.SASA import ShrakeRupley

s = MMCIFParser(QUIET=True).get_structure("m", str(cif))
ShrakeRupley().compute(s[0], level="R")          # 每残基 SASA
sasa = {r.id[1]: r.sasa for r in s[0]["A"]}
df["SASA"] = df.resnum.map(sasa)
# 只在高置信区域上做后续解读
print(df[df.pLDDT > 70].sort_values("SASA").head())
```

### 8.6 结构比较与搜索（命令行）

```bash
# 两两比较
TMalign model_A.cif model_B.cif | grep -E "TM-score|RMSD"

# Foldseek：建库后搜索（数据库可用 foldseek databases 下载 PDB / AFDB 子集）
foldseek databases PDB pdb_db tmp
foldseek easy-search query.cif pdb_db result.m8 tmp --format-output "query,target,evalue,alntmscore,prob"
```

### 8.7 可视化

| 工具 | 适用 |
| :--- | :---: |
| **ChimeraX**（UCSF） | 桌面首选，免费学术；`color bfactor palette alphafold` 一条命令按 pLDDT 上色 