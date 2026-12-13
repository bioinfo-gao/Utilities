# 职位分析：Translational Bioinformatics & Data Sciences Consultant（GeoMx 空间转录组方向）

> 原文：`/home/gao/Utilities/company/Application/Job_Description.txt`（23 行，无公司名、无职位号、无地点、无薪酬）
> 匹配度依据：`/home/gao/Utilities/company/CV_master.json`（母版，不凭记忆）。**〔事实〕= 原文或母版可查；〔判断〕= 我的推断。**
> 日期：2026-12-10。内部文档，尚未生成简历版本。

## 1. 结论（先看这里）

1. **这是一份"合同顾问"岗位，核心只有一件事：把 Phase 1 临床试验里的 GeoMx 全转录组空间数据分析、解读并写成可发表/可进 BLA 的材料。**〔事实〕标题含 Consultant，"ongoing Phase 1 studies"。
2. **匹配度：高，但有两个硬缺口要正面处理。**
   - 强：translational data science（Biogen 同类岗位）、病人队列（Miami IBD、TCGA-PAAD）、R+Python、空间（Visium）、发表记录、AI/ML。
   - **缺口 1：GeoMx 实操——母版里没有任何证据。** 目前空间只核实过 Visium（母版 `pending_questions` 第 1 条）。
   - **缺口 2：Spotfire——母版里没有任何证据。**
3. **GeoMx 与 Visium 在统计上有本质区别（ROI 是人工圈选的"区域"，不是规则网格的 spot），这恰好是你的强项能发挥的地方**：伪重复（同一病人多个 ROI）、归一化、检测限。写 cover letter 时第一段就应回应这一点，而不是笼统说"有空间经验"。
4. **需要你先回答的事实问题：见 §5。** 在这些问号没有答案前，简历里 GeoMx / Spotfire 一律不能写成"用过"。

## 2. 基本信息

| 项 | 内容 | 来源 |
| :--- | :---: | :---: |
| 雇主 | 匿名 "biotech client"（生物技术公司） | 事实 |
| 岗位性质 | 顾问/合同工；发布方多半是猎头或咨询公司 | 判断（"Our biotech client"措辞） |
| 研究阶段 | Phase 1 临床试验（安全性/剂量，样本量通常很小） | 事实 |
| 产出去向 | 论文 + 未来 BLA 递交材料 | 事实 |
| 汇报对象 | "scientific leadership"（科学负责人层） | 事实 |
| 缺失信息 | 公司名、地点/是否远程、合同期、工时、费率 | 事实：原文未给 |

## 3. 职责逐条拆解与你的对应

| 原文职责 | 实际含义〔判断〕 | 你的证据（母版 id） | 评估 |
| :--- | :---: | :---: | :---: |
| 主导 GeoMx 全转录组空间数据分析 | 从 DCC/PKC 文件或 GeoMx 标准输出做 QC、归一化、ROI/AOI 间差异表达、通路分析；病人×区域的嵌套设计 | `ath_spatial_pilot`（Visium）、`bio_ngs`（Biogen spatial） | **部分；GeoMx 本身未核实** |
| R、Python、Spotfire：统计、建模、可视化 | R/Python 写分析；Spotfire 是药企内部给非编程同事看数据的交互仪表盘 | R/Python 全程；Spotfire 无 | **Spotfire 缺** |
| 开发并优化分析流程，保证可复现与数据完整性 | 流程化（脚本、版本、校验），药企环境可能要求审计留痕 | `ath_decision_table`、`ath_nfcore`、`ath_agent` | 强 |
| 解读生物学发现，写图、报告、科学叙事 | 对着临床团队讲"这个信号意味着什么" | `bio_pkpd`、Miami 与 Nature Immunology/PNAS 等合作发表 | 强 |
| 给跨职能团队技术与科学指导 | 向临床、转化医学、生物标志物团队解释方法 | `bio_hiring`、Biogen/Miami 协作 | 中强 |

## 4. 要求与优先项的匹配

| 原文要求 | 母版证据 | 状态 |
| :--- | :---: | :---: |
| 生信/计算生物/转化研究背景 | Biogen Translational Data Science；Miami 肿瘤/免疫/IBD 病人队列 | ✅ 强 |
| 空间转录组 + 复杂数据 | Visium pilot；Biogen "spatial transcriptomics" | ⚠ 仅 Visium 有证据 |
| 统计、建模、可视化 | 全程；`ath_spatial_pilot` 里的独立互证与双跑检验 | ✅ 强 |
| R 和/或 Python + Spotfire | R/Python ✅；Spotfire ❌ | ⚠ 一半 |
| 在生物学语境中解读数据 | PhD 癌症生物学 + 多篇合作发表 | ✅ 强 |
| 〔优先〕GeoMx DSP 与全转录组分析 | 无 | ❌ 缺 |
| 〔优先〕RNA-seq 与 TCGA | RNA-seq 全面；TCGA-PAAD 生存分析（177 例，OS/DFI/DSS/PFI）`mia_survival*` | ✅ |
| 〔优先〕论文与稿件撰写 | 母版 20+ 篇，含 BMC Genomics 2023（scRNASequest）、Nat Immunol 2022 | ✅ |
| 〔优先〕生物技术/制药临床开发 | Biogen（PK/PD、基因治疗）；Miami 病人队列 | ✅（**不是缺口**） |
| 〔优先〕AI/ML 应用 | CWRU BBB 通透性预测（Bioinformatics 2017）；Athenomics LLM agent 工作流 | ✅ |

## 5. 需要你回答的问题（影响简历写法）

1. **有没有用过 GeoMx 或 NanoString 的任何产品**（GeoMx DSP、nCounter、GeomxTools/NanoStringNCTools、标准 DCC 输入）？Biogen 的 "spatial" 具体是哪个平台？
2. **有没有用过 Spotfire**，或类似的交互仪表盘（Shiny、Tableau、Power BI）？
3. 药企 Phase 1 数据环境里，是否有 GxP / 21 CFR Part 11 / 审计留痕的实际经验？（母版 `pending_questions` 里"仍无证据"。）
4. 能否远程？Boston 本地 onsite 是否可行？（原文无地点，但母版记录你在 Boston。）

## 6. 若投递：写法建议〔判断〕

- **Cover letter 第一段**直接回应 GeoMx 的统计难点：同一病人多个 ROI ⇒ 必须用混合效应或 pseudobulk 式聚合，不能把 ROI 当独立样本；归一化与检测限（LOQ）选择直接决定哪些基因能进差异分析。这正是你在 scRNA/spatial 里反复强调的"伪重复"。
- **缺口正面承认**：GeoMx 是同一类"区域级 bulk 空间数据"，方法论与 Visium/pseudobulk 一脉相承；如果问题 1 的答案是"没用过"，就写"熟悉其数据结构与分析方法，工具链上手快"，**不写成用过**。
- **Spotfire**：如无经验，写"以 R/Python 交付交互式结果（Shiny 等），可快速迁移到 Spotfire"，**前提是确实做过 Shiny**，否则不写。
- 简历版本：从 Biogen 相关的 `cv_version_*.json`（如 BMS 版）复制；空间放最前；Miami IBD 病人队列与 TCGA-PAAD 生存分析放显眼位置。
- **Phase 1 样本量小**：报告里要有"小样本、探索性、不做确证性推断"的分析口径，这与你的"不说没做过的检查"原则一致。

## 7. 风险与不确定性

- **匿名雇主 + 可能经猎头**：无法核实公司背景，也无法判断是否会要求现场工作。
- **合同岗位**：无福利、期限不明；与你目前在 Athenomics 的独立承包身份是否冲突，需要自己评估。
- **JD 过短**（23 行）：没有写年限、学位、签证要求。"Strong background" 之类措辞无法量化。

---

# 专有名词注释

> 按原文出现顺序。**〔事实〕= 公开定义；〔注〕= 与本职位相关的补充判断。**

| 名词 | 全称 / 含义 | 与本职位的关系 |
| :--- | :---: | :---: |
| **Translational bioinformatics** | 转化生物信息学：把实验室/组学数据转为临床可用结论（生物标志物、疗效机制、患者分层） | 本岗位的核心领域 |
| **Data Sciences Consultant** | 数据科学顾问：合同制，按项目付费 | 说明岗位非全职 |
| **Phase 1 clinical study** | I 期临床试验：首次在人体评估安全性、耐受性和剂量，通常几十人以内 | 样本量小，统计口径要保守 |
| **BLA** | Biologics License Application，生物制品许可申请，向美国 FDA 递交的上市申请 | 说明药物是生物制剂（抗体、基因/细胞治疗等）；你的分析可能进入申报资料 |
| **GeoMx** | NanoString（现属 Bruker）的 Digital Spatial Profiler 平台：在组织切片上选定区域，按区域定量 RNA 或蛋白 | 本岗位的核心平台 |
| **DSP** | Digital Spatial Profiler，数字空间分析仪，GeoMx 的仪器名 | 同上 |
| **Whole-transcriptome (WTA)** | 全转录组图谱：GeoMx 中指覆盖约 18,000 个基因的 Human WTA（探针杂交，非 mRNA 全长测序） | 区别于只测几十到几百基因的 panel |
| **ROI / AOI** | Region / Area of Interest，感兴趣区域：人工圈选或按荧光标记分割的区域（如 CD45+ 细胞区） | GeoMx 的观测单位，不是细胞也不是规则网格 |
| **Spatial transcriptomics** | 空间转录组：保留组织位置信息的基因表达测量 | 你已有 Visium 经验 |
| **Spotfire** | TIBCO Spotfire（现属 Cloud Software Group）：药企常用的交互式数据可视化/仪表盘软件 | 用来把结果给不写代码的临床同事看；**你的母版无证据** |
| **R / Python** | 两种分析语言 | 你的主力 |
| **Reproducibility / data integrity** | 可复现性 / 数据完整性：同一输入得同一输出，数据可追溯、不被篡改 | 药企环境强调审计留痕（GxP、Part 11 的前提） |
| **Cross-functional teams** | 跨职能团队：临床、转化医学、生物标志物、生物统计等 | 你需要向非生信同事解释方法 |
| **NanoString** | 美国公司，GeoMx、nCounter 平台的开发者，2024 年被 Bruker 收购 | 平台背景 |
| **RNA-seq** | RNA 测序，定量基因表达 | 你的日常工作 |
| **TCGA** | The Cancer Genome Atlas，癌症基因组图谱，公开的肿瘤多组学 + 临床数据 | 你做过 TCGA-PAAD（胰腺癌）生存分析 |
| **AI/ML** | 人工智能 / 机器学习 | 你的 CWRU BBB 预测与 Athenomics LLM agent |
| **Biotech / pharma clinical development** | 生物技术 / 制药公司的临床开发（把候选药推进临床试验的阶段） | Biogen 经历对口 |

## 补充：本文用到的相关术语（非原文，供理解）

| 名词 | 含义 |
| :--- | :---: |
| **LOQ** | Limit of Quantitation，定量限：GeoMx 中用阴性探针估算，低于它的基因视为未检出 |
| **Q3 normalization** | 第三四分位数归一化：GeoMx 的常用归一化方法之一，另有 TMM 等 |
| **GeomxTools / NanoStringNCTools** | NanoString 官方的 Bioconductor R 包，读取 GeoMx 的 DCC/PKC 文件并做 QC |
| **DCC / PKC** | GeoMx 的原始数据格式：DCC 为每个 ROI 的计数文件，PKC 为探针定义文件 |
| **Pseudoreplication（伪重复）** | 把同一病人的多个 ROI 当独立样本，使 p 值虚低；应用混合效应模型或聚合 |
| **LMM** | Linear Mixed Model，线性混合效应模型：处理 ROI 嵌套于病人的设计 |
| **GxP** | Good x Practice 的统称（GLP/GCP/GMP），药企受监管流程的质量规范 |
| **21 CFR Part 11** | 美国 FDA 关于电子记录与电子签名的法规 |
| **OS / DFI / DSS / PFI** | 总生存期 / 无病间期 / 疾病特异生存期 / 无进展间期：TCGA 的四个临床终点 |
