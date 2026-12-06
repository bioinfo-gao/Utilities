# GitHub 账号 bioinformatics-gao（2015–2017）工作整理（内部，不对外）

> 整理日期：2026-12-06。账号 https://github.com/bioinformatics-gao，共 10 个公开仓库（2015-05 至 2017-11 创建）。
> **与 Biogen 时期的仓库不是同一个账号**：Biogen 的 `Splicing_temp` 在 `bioinfo-gao` 账号下，已整理在同目录 `Biogen_projects_inventory_cn.md`。
> 来源与证据分级：
> - **A** = 我读了仓库文件内容（README、笔记、脚本头部）；
> - **B** = 只见目录名/文件名/提交信息；
> - **E** = 来自邮箱 biology.gao@gmail.com 的邮件原文（uid 见各条）；
> - **P** = 来自 CV_master.json 的发表条目或 Google Scholar（2026-12-06 抓取，41 条）。
> **没做的事**：没有克隆仓库、没有打开任何 xlsx/pptx/大表的内容，没有核对脚本逻辑；下面凡是"做了什么"都来自 README/笔记/邮件的文字，不是我复核结果。

## 0. 时间线总览

| 时期 | 单位/职位 | 本账号里对应的仓库 | 发表（Scholar/CV） |
| :--- | :---: | :---: | :---: |
| 2013（硕士期间） | Boston University MS, Computer Information Systems（2013-05 毕业） | `BU-Java-Web-application` | — |
| 2015-02 → 2015-07 | UMass Chan，Horae Gene Therapy Center，Postdoc（生信） | `UMMS-projects` | Xie 等，Mol Ther 2017（AAV 短发夹） |
| 2015-07 → 2016-07 | Case Western Reserve Univ.，AI in Drug Discovery 中心，Postdoc | `CASE-BBB-prediction-{Data,code,Java-Weka-code}` | BBB, Bioinformatics 2017；GBM, BMC Genomics 2016；IBD 药物, AMIA 2016 |
| 2016-10 → 2021-12 | Univ. of Miami Sylvester，Biostatistics & Bioinformatics Core，Senior Bioinformatics Scientist | `Bioinfo-R-code`、`test-R`、`Miyoung_Motif`、`MEME-Motif-Analysis`、`RNA-seq-Manuel_Picon_Ruiz` | PathwaySplice 2018、Brief Bioinform 2019、coMethDMR 2019、Nat Immunol 2022 等 |

## 1. 逐仓库整理

| 仓库 | 创建 / 最后更新 | 内容（级别 A，除非另注） | 对应的工作 |
| :--- | :---: | :--- | :---: |
| `UMMS-projects` | 2015-05-08 / 提交止于 2015-05-11 | README：UMMS 的两个项目——①比对与组装；②插入/缺失（indel）及重组的检测与统计。目录：`PacBio-indel-script/{Wt-Sg2,Wt-Sg5}`、`alignment-quantity-selector/`（`data_selector.py` 按读长 1800–2600 bp 与质量分选 PacBio filtered_subreads 的 FASTQ；`reads_length_and_quality.py`）、`useful-tools/`（blast、makeblastdb、fastq2fasta、bowtie2 建库/比对脚本）、`scripted-not-used/`。提交信息（B）："HDR cacluated for Wt, Sg2, Sg5"、"For Wt for Sg2 compare"。 | 基因治疗 AAV/CRISPR 的 PacBio 长读长分析：对 Wt、Sg2、Sg5 三组计算 HDR（同源重组修复）比例。与简历的 "AAV/CRISPR optimization; long-read NGS data analysis" 相符 |
| `CASE-BBB-prediction-Data` | 2016-06-05 / 2022-09 | `Readme.txt` 描述三个文件夹：Supplementary-data（S1 训练/验证药物 BBB±；S2 **43 个 MedDRA HLGT** 的 CNS 相关副作用/适应症特征；S3 独立测试集 **161 个药物**（化学特征取自 Doniger 2002）；S4 SIDER 药物的预测；S5 预测为 BBB+ 药物的临床观察）；Intermediate-data（副作用/适应症 PT 级别矩阵）；Data-in-paper（SVM 核函数比较、特征组比较、权重最高/最低 HLGT、独立集性能、化学+表型联合、**110 个预测 BBB+ 药物**的分类）。`Supplementary-Tables.xlsx`。 | 论文 *Predict drug permeability to blood–brain-barrier from clinical phenotypes: drug side effects and drug indications*，Bioinformatics 33(6):901-908（2017，Scholar 引用 113） |
| `CASE-BBB-prediction-Java-Weka-code` | 2016-06-05 / 2025-01 | Java + Weka：`SaveLoadModel_{Chemical,Indication,43CNS,Chemical_Indication}_Doniger_0306_NO_CNS.java`（化学特征 / 适应症 / 副作用 / 联合特征四种输入的模型保存加载）、`P_Value.java`；目录 `S0320_Final_Kernel_Radical`（SVM 核函数比较，对应论文 Table 1）、`SOC_2002_Doniger`、`SOC_1208_with_0125`、`chemistry_0327`；另有 BACKUP/BAK0304/Rubbish（备份与废弃）。 | 同上论文的模型训练与评估代码 |
| `CASE-BBB-prediction-code` | 2016-06-05 / 2025-01 | README："python code for BBB prediction project"（末两行是 2025-01-01 用另一账号补的测试行，无内容）；目录 `CNS`、`SIDER`、`grouping`、`without-2005-BBB`、`2006-2004-data-for-validation`（B）。 | 同上论文的 Python 部分（特征分组、SIDER 数据处理、外部验证） |
| `Bioinfo-R-code` | 2016-11-17 / 2020-11 | 目录 `Code From Lily`（B）：`Methylation-Comparison_Lily_3-18-2016.R`、`methylation_iSVA_4-8-2016.R`、`RNASeq-visualization-PCA_script.R`、`RNAseq-comparison.R`。**文件名 "Lily" 指 Lily Wang 实验室（Miami）**；是别人给的参考代码，不是本人原创（仅由文件夹名推断，未读内容）。 | Miami 初期学习/借用的甲基化（iSVA）与 RNA-seq 可视化脚本；之后参与 Brief Bioinform 2019（DMR 方法评估）与 coMethDMR（NAR 2019） |
| `test-R` | 2016-11-05 | `testR.R` 一个很小的测试文件。 | 无实质内容，**不整理进简历** |
| `RNA-seq-Manuel_Picon_Ruiz` | 2017-11-18 | `Differential_RNAseq_ZG1.Rmd`：载入 count、CPM 过滤（至少 2 个样本 0.5 CPM）、`varianceStabilizingTransformation`、PCA/热图、封装函数 `DESeq_2group` / `DESeq_2group_wAnno`（支持加批次协变量 `~ condition + type2`）；`Experiment design and analysis to perform.pptx`（实验设计）。 | **Miami 咨询项目 #202**（邮件 E，见 §2）：Slingerland 实验室 Manuel Picon-Ruiz，E1 与 E2 处理样本的 RNA-seq，2017-11-09 立项，免费（由 Chen 豁免），分析人 Gao, Zhen / Ban, Yuguang |
| `Miyoung_Motif` | 2017-11-22 | `EZH2 canonical_737`、`EZH2 non canonical_597` 两份基因表（q<0.05）、`feature_id3.R`（按基因名取 ensembl gene/transcript ID）、`text2excel.R`；参考文献 JJ David Ho 等 Cell Rep 2016 的 PDF。 | **Miami 咨询项目 #189**（E）：Miyoung Shin（Slingerland 实验室）的 EZH2 药物/敲低 RNA-seq。8 个样本（231-shScram / shEZH2 / DMSO / EPZ5687 各 2 重复），两组对比，之后请求火山图、IPA 上游调控因子、GSEA（MSigDB 规范通路，按 Wald stat 排序）、对"EZH2 canonical 737 基因 / non-canonical 597 基因"做转录因子结合位点分析。详见 §2 |
| `MEME-Motif-Analysis` | 2017-11-20 / 2017-11-22 | `Motif_analysis_ZG1.Rmd`（取峰顶 summit 周围 100 bp 序列，R + seqinr）、`Note_for_procedure`（A，完整流程：MEME `-mod zoops` 无库发现 → MEME-ChIP + HOCOMOCOv10 → FIMO 扫描 → 过滤短序列 → 统计含 motif 序列占比）、`UTR_5_ensembl_GRCh38_gcv26.csv`（5'UTR 序列表）、`eIF5B pSILAC_up.csv`、`seq.WT.BM.SMC1.summit_{up,...}.txt`、`meme_out/`。笔记里的统计结果：**up 1344/3024 = 44.4%；no_change 101/4141 = 2.4%；down 137/1739 = 7.9%**。 | 结构上是 **David（JJ David Ho）的项目**（笔记中路径 `David_MEME`；邮件 #130 "Elucidation of stress-specific translation machineries"，2017-04 完成，收费 $1500，分析人 Chen / Ban / Gao）的 motif 分析。**这一对应是我从路径和主题推断的，邮件没有直接写 MEME 这一步**，需你确认 |
| `BU-Java-Web-application` | 2016-06-06 | Boston University Advanced-Java 课程代码：`Account`、`Brokerage`、`Stock`、`Customers`、`UseJTable`，以及一批建表类（Account、StockHistory、StockQuotes、Transaction 等）。README：Advanced-Java coursework。 | 硕士课程作业（模拟券商账户/股票的数据库应用）；**与生信无关，只作为 CS 训练背景一句话带过** |

## 2. 邮件交叉核对（biology.gao@gmail.com，级别 E）

| 邮件 | 日期 | 内容 | 用途 |
| :--- | :---: | :--- | :---: |
| "the project list I did"（uid 1624e9933bf4ee6d） | 2018-03-22 | 你自己发给自己/家人的 Miami Core 项目清单，节选 6 项：**#130** Ho JJ David（Biochemistry & Molecular Biology），translation machinery RNA-seq，2017-04 完成，$1500，Chen / Ban / Gao；**#140** Nagathihalli（Surgery），胰腺癌 CREB 信号 RNA-seq，2017-04，$1000+$500，Ban / Gao；**#189** Slingerland / Miyoung Shin，表观遗传药物 RNA-seq，2017-10，免费；**#202** Slingerland / Manuel Picon-Ruiz，E1/E2 处理，2017-11，免费，进行中；**#219** Brothers / Chee（Psychiatry），不同剂量药物处理细胞系，2018-01，收费；**#231** Pahwa（Microbiology & Immunology），外周 Tfh 与流感疫苗应答，基金申请，2018-02。 | 证明 Miami 早期（2017–2018）的咨询项目与分析人角色 |
| "Fw: Earlier results for RNA-seq analysis"（uid 17e2e3c312605bf9） | 2017-10-25 → 2019-11 | Miyoung 项目全程：8 样本 STAR/TopHat 比对（总比对 95–97%，重复率约 5%）→ DESeq → 重做（FC 方向反了，改为 EPZ5687 vs DMSO、shEZH2 vs shScram）→ 610 个交集基因（EPZ5687_up ∩ shEZH2_down，log2FC>0.5, q<0.05）→ 火山图 → IPA → 热图（行 z-score）→ GSEA（1,330 条 canonical pathway，FDR q<0.25）。2019 年 Hari（Harikumar Kuzhuvelil Bhaskaran Nair）写 EZH2 论文再来索取数据。 | 邮件主要由 Ban, Yuguang（James）回复，你在抄送/转发；**邮件里没有写你本人具体做了哪一步**，所以简历/个人陈述里不能写成"独立完成" |
| "second review for Houston BBB prediction Bioinformatics"（uid 17f62f096bfcb986，BIOINF-2021-2284.R1） | 2022-03 | 你作为审稿人，审另一篇（Houston 组）BBB 预测稿，R1 稿已提交审稿意见，2022-03-20 有决定通知。 | 对应 CV 里 "reviewer: Bioinformatics" |
| PacBio 相关：2015-05/06 "Re: Application of bioinformatics position" 等 | 2015 | 只匹配到求职往来，**没有读到 UMass 项目本身的邮件**。 | 不足以补充 UMass 项目细节 |

## 3. 仓库工作 ↔ 发表对照（Scholar 41 条中与本账号直接相关的）

| 工作 | 论文（Scholar） | 引用 | 本人角色 |
| :--- | :---: | :---: | :---: |
| BBB 预测 | Gao, Chen, Cai, Xu. Bioinformatics 33(6):901-908, 2017 | 113 | **第一作者** |
| 胶质母细胞瘤基因组 | Chen, Gao, Wang, Xu. BMC Genomics 17(S7):516, 2016 | 19 | 第二作者 |
| IBD 药物转录谱 | Cai, Chen, Gao, Xu. AMIA Summits 2016:22 | 12 | 第三作者（CV 注 Marco Ramoni Distinguished Paper Award Finalist） |
| AAV 短发夹 | Xie 等. Mol Ther 25(6):1363-1374, 2017 | 171 | 合作者（对应 UMass 期的 PacBio/AAV 分析；**Scholar 列的作者序里本人位置我没有核对**） |
| Miami：差异剪接 | PathwaySplice, Bioinformatics 34(18):3220, 2018 | 4 | 第三作者 |
| Miami：甲基化 | Mallik 等. Brief Bioinform 20(6):2224, 2019；coMethDMR, NAR 47(17):e98, 2019 | 137 / 46 | 合作者 |
| Miami：核心平台共同分析 | Nat Immunol 2022（Moro 等，40）、PNAS 2022（32）、Cancer Res 2021 ×2、MCT 2021、Cell Rep 2023、IBD 2020（ACE2/TMPRSS2，211）等 | — | 分析合作者 |

Scholar 另有 **2016–2017 水文方向 2 条 AGU 摘要**（Z Gao 为第一作者：全球水文模型先验参数估计；降水估计不确定性对洪水建模的影响）——与本账号仓库无关，似为你早期（BU 之后/与另一研究者）工作，未在 CV_master 里，**是否收进工作史请你决定**。博士期（Iowa，2003–2008）与 WashU/Nevada 博后期的 Scholar 条目属于湿实验，未整理。

## 4. 需要你确认的事项

1. **⚠ 凭据泄露风险（建议处理，我没有动）**：
   - `RNA-seq-Manuel_Picon_Ruiz` 的根目录有名为 `github`（1679 字节，形态上像 SSH 私钥）、`github.pub`、以及 **`setthe github password`**（3060 字节）三个文件；
   - `UMMS-projects` 根目录有 `y` 和 `y.pub`（1675 字节，同样像一对 SSH 密钥）。
   - 两个仓库都是**公开**的。我**没有读取这些文件内容**，仅凭文件名与大小判断；如果确为私钥，应视作已泄露，到 GitHub / 相应服务上作废这些密钥并改密码。仓库可见性按你 08-04 的决定不动。
2. `MEME-Motif-Analysis` 是否确为 David（JJ Ho，项目 #130）的工作？笔记里 SMC1 summit 与 eIF5B pSILAC 的关系我没有核实。
3. Miami 项目（#130 / #140 / #189 / #202 / #219 / #231）里你**具体负责哪些步骤**（邮件里多是 Ban 在回信）？定了才能写进简历要点。
4. 仓库里的 `Rubbish/`、`BACKUP/` 等备份目录，以及 `CASE-BBB-prediction-code` 的内容，我没有展开读。
5. AGU 水文两条摘要是否纳入工作史。

## 5. 本文没有覆盖

Gmail 只用了 3 个关键词搜索（Miyoung / PacBio / Picon / blood-brain）；`zorin.gao@gmail.com`（只读授权邮箱）和 Miami、Yahoo 邮箱没有逐个检索；UMass、CWRU 时期没有找到项目级邮件。简历整理（`CV_master.json`）没有改动。
