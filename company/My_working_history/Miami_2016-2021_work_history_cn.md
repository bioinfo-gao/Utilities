# University of Miami（Sylvester Cancer Center, Biostatistics & Bioinformatics Core）工作整理，2016-10 至 2021-12（内部，不对外）

> 整理日期：2026-12-06。职位：Senior Bioinformatics Scientist（CV 写法；入职通知邮件写 "Associate Scientist Position"）。
> **核心证据在邮件，不在 GitHub**：Miami 期间你基本没用 GitHub，只留下 5 个零散仓库。2022-01-06 你离职前把约 75 封工作邮件从 zhen.gao@med.miami.edu 转发进 biology.gao@gmail.com，这批转发件就是 Miami 工作的主档案。
> 证据分级（每条后面标注）：
> - **E1** = 我读了该邮件正文；**E2** = 只见到邮件主题行与发件人/日期，没读正文；
> - **G** = 仓库文件名/README（没读脚本逻辑）；**P** = 发表条目（CV_master.json 与 Google Scholar 2026-12-06 抓取）。
> **读了多少**：转发件约 75 封里我读了 16 封正文（含项目清单那封和 Miyoung 那串 40 多条的长线程），其余约 60 封只读了主题行，见 §8 的"未读清单"。**所有"我做了什么"都来自邮件里你自己写的话或别人对你的请求；邮件多数由 Ban, Yuguang（James）回复，所以凡看不出你本人负责哪一步的，都写成"参与"，不写成"独立完成"。**
> 安全提示：转发件里有第三方明文凭据（Schatz 实验室 EGA 数据账号密码出现在 17e2e3e1d8977837 的引文里）和一封主题为 `.smbcredentials` 的邮件、`mount disk / fstab` 邮件。**本文不抄录任何凭据**；建议你确认这些是否仍有效，必要时让对方改密码。

## 0. 结论先行

| 项目 | 内容 |
| :--- | :---: |
| 在职时间 | 2016-10-03（入职培训）→ 2021-12（CV）；2022-01-06 批量转发邮件，2022-01-10 入职 Biogen |
| 工作地点 | Soffer Clinical Research Building 10 楼（1120 NW 14th St）；后期 RMSB/CRB 一带有会议 |
| 所在组 | Biostatistics & Bioinformatics Core（BBC），负责人 Xi Steven Chen；与 Yuguang "James" Ban（邮件里最常与你配合的资深分析员）、Lily Wang（甲基化/统计方法）、Deukwoo Kwon（统计）共事 |
| 工作形式 | 服务型 Core：全校 Sylvester 各实验室提交需求单，分"收费 / 免费 / 基金预备"三类（见 2018-03-22 项目清单邮件） |
| 数据类型 | bulk RNA-seq、ChIP-seq、ATAC-seq、WES、DNA 甲基化芯片（Illumina）、差异剪接、TCGA/公共数据生存分析、IBD 病人 RNA-seq、IPA/GSEA 通路分析 |
| 与发表的对应 | CV 列出的 Miami 期发表共 13 条（见 §6），其中你是分析合作者 |
| 本人带头/主要执行的（邮件里可以直接看到） | Karoline Briegel 实验室 ChIP-seq×RNA-seq 交叉比较；Schatz 实验室 DLBCL 生存分析；Malek 实验室 IL-33 RNA-seq 差异分析与 ATAC-seq 数据交付；Abreu 实验室 IBD 病人 RNA-seq 样本归类（PCA/聚类）与 ACE2/TMPRSS2 分析；Peng Zhang 剪接项目（rMATS+DEXSeq+MEME）的执行 |

## 1. 时间线

| 时间 | 事件 | 证据 |
| :--- | :---: | :---: |
| 2016-09-30 / 10-03 | HR 放行，2016-10-03 参加入职培训，2016-10-04 到 Soffer 10 楼 1054 室上岗；领到 UM 邮箱 zhen.gao@med.miami.edu（指向 zxg161@miami.edu） | E1 17e2e7639c05c218 |
| 2017-02-17 | Ban 把 Yakoub 项目 RNA-seq 的 fastq 位置给你并把你加进 Trello 上的 RNA-seq 管线；你回复"从今天下午到周末跑 pipeline" | E1 17e2e706f06666e8 |
| 2017-03 → 04 | 项目 #130（David Ho，RNA-seq，收费 $1500，Chen/Ban/Gao）、#140（Nagathihalli，胰腺癌 CREB 信号，$1000+$500）完成 | E1 1624e9933bf4ee6d |
| 2017-06-01 | 甲基化签名项目（Goel/Kandimalla，Baylor Scott & White；Lily Wang 做分析，你在抄送） | E1 17e2e6a99d8b577d |
| 2017-07-19 | Ban 把 Peng Zhang 剪接项目分给你：整理 rMATS + DEXSeq 结果（2015 年 185 个基因，2016+2017 合并 95 个基因）→ 5 类剪接汇总 → DEXSeq 作图 → 取序列跑 MEME | E1 17e2e683fbf6f22b |
| 2017-10 → 2018-01 | 项目 #189（Miyoung Shin / Slingerland，EZH2 药物与敲低 RNA-seq）：DESeq→IPA→GSEA→火山图→TFBS；2019 年 Hari 再来要数据 | E1 17e2e3c312605bf9 |
| 2017-11 | 项目 #202（Manuel Picon-Ruiz / Slingerland，E1/E2 处理 RNA-seq） | E1 1624e9933bf4ee6d；G `RNA-seq-Manuel_Picon_Ruiz` |
| 2018-01 → 02 | 项目 #219（Chee，精神科，不同剂量药物处理细胞系，收费）、#231（Pahwa，外周 Tfh 与流感疫苗，基金申请） | E1 1624e9933bf4ee6d |
| 2018-02 → 03 | DMR 比较论文（Saurav Mallik 与 Lily Wang）：运行 comb-p 等方法，建 `DMR-comparison` 与 `getClusters` | G；P Brief Bioinform 2019 |
| 2019-08 → 11 | 把 Miyoung 项目全部结果打包给 Hari（EZH2 论文） | E1 17e2e3c312605bf9 |
| 2019-10 → 11 | Schatz 实验室：TFRC 与 GAK 在 775 例 DLBCL 中的表达与生存（EGA 数据集 EGAD00001003600，约 50 小时下载，由 Ban 完成），你写生存分析代码出 8 张图 | E1 17e2e3e1d8977837 |
| 2020-03 | Abreu 实验室 IBD 论文：病人 RNA-seq 组织类型归类（5 个 NA 样本）、重复样本、ACE2/TMPRSS2 差异表达 | E1 17e2e1331d5a305b |
| 2020-05 → 10 | Briegel 实验室 LBH 的 ChIP-seq/RNA-seq 交叉比较（见 §3.4） | E1 17e2e1a07b372d98 |
| 2020-07 | NanoDox 稿（Schatz；Cancer Research），你是作者之一 | E1 17e2e3d6ea00f1f5 |
| 2020-08 → 10 | Malek 实验室 IL-33/FP/Combo 8 个样本 RNA-seq 的差异分析与四组 ANOVA；ATAC-seq（含 SLE 4 样本）相关矩阵与原始数据共享（约 200 GB） | E1 17e2e22bf5d59ed7、17e2e188164da217 |
| 2020-09 → 10 | WES：Tumoroid WES 路径、你写了 markdown 流程文档；4 张生存曲线图请 Lily、James 过目 | E1 17e2e1f1096abd7d、17e2e1c0a4ba2b41 |
| 2020-10 | Calpain 测序项目（Merchant 实验室 Siddharth Mehra）：EV vs KO、EV vs K84 两组，要求做 IPA + GSEA | E1 17e2e16c618d6c92 |
| 2021-07 | LBH 稿投 Cancer Cell（CANCER-CELL-D-20-00636）；邮件转发 | E2 17ac5b67d275bdc0 |
| 2022-01-06 | 批量转发 Miami 邮件进私人邮箱；2022-01-10 转 Biogen | E2 |
| 2022-02 → 12（离职后） | 仍协助 Miami 稿件：Material and Methods（Leclerc, Guy）、authors names、ChIP-seq GEO 数据库（Ban、Gokulan）；Cell Reports 2023 p53 稿对应 Gokulan | E2 |

## 2. 方法与工具（汇总自邮件里写出的 Methods）

| 类别 | 工具 / 做法 | 证据 |
| :--- | :---: | :---: |
| RNA-seq | STAR / TopHat 比对（比对率 95–97%，重复率约 5%）、DESeq / DESeq2、VST、PCA、热图（行 z-score）、火山图、四组 ANOVA；GSEA 按 Wald 统计量预排序（MSigDB 1,330 条 canonical pathways，FDR q<0.25）；IPA 上游调控因子 | E1 |
| ChIP-seq | FastQC 0.11.4 + MultiQC 1.7；BWA 0.7.17 比对到 hg38；samtools 1.3 合并公共数据多段；窄峰 MACS2 2.1.1，宽峰（H3K27me3）SICER 0.1.1；DiffBind 1.20 差异峰；goldmine 1.0 注释；ChIPQC；bigWig；无重复时只出 log2FC、不出 p 值 | E1 17e2e1a07b372d98 |
| ATAC-seq | 时间序列小鼠 ATAC、人 ATAC 12 样本、SLE 4 样本；相关矩阵与 QC；方法文档 Methods-2020-08-25.docx | E1 17e2e188164da217、17e2e22bf5d59ed7 |
| 剪接 | rMATS + DEXSeq（5 类剪接）；之后取序列做 MEME motif；R 包 PathwaySplice（论文） | E1 17e2e683fbf6f22b；P |
| 甲基化 | Illumina 芯片、M 值 vs β 值、delta-β 过滤（>0.15）、LASSO/SVM 建模；DMR 方法比较（comb-p、Bumphunter、LASSO） | E1 17e2e6a99d8b577d；G |
| 生存分析 | Cox 与 log-rank KM；按高低表达分组（中位数 vs 上下 25%）；加 censoring 标记 | E1 17e2e3e1d8977837 |
| WES | Tumoroid WES；Mutect2 流程见 2026 年已读的 Miami 邮件整理（`Utilities/Bioinfo/Survival/Miami/`） | E1；见本目录 CV 版本表 |
| 基础设施 | Pegasus HPC（`/projects2/med/bbc`，sshfs 挂载）、Box 共享、BaseSpace、服务器 `/data/ZG/`、Trello 管线看板、`mount disk / fstab / smbcredentials` 一组转发件 | E1/E2；G `Linux_and_Cluster_for_Omics` |

## 3. 项目目录（按合作实验室/PI）

> "我的角色"一列只写邮件里能直接看到的。

### 3.1 Moro / Malek 实验室（Treg、IL-2、IL-33；Dept. Microbiology & Immunology）

> **ATAC-seq 接手关系（你 2026-12-06 口述，用户陈述，非文档证据）**：ATAC-seq 流程最初由 Aimin Yan 做（GitLab `AtacSeq` 仓库 91 次提交全是他的，2017-09 → 2018-04；他是 Nat Immunol 2022 的作者之一）。他在 Miami 工作约一年半后离开，你接手并做了约三年半（约 2018-04 → 2021-12），**ATAC-seq 绝大部分工作由你完成**；当时你不会用 git，所以没有提交记录。
> 与现有证据是否吻合：①提交截止 2018-04，与"他走后你接手"的时间一致；②2020 年邮件里你在做 ATAC-seq 相关矩阵、方法文档（Methods-2020-08-25.docx）、200 GB 原始数据共享；③Nat Immunol 作者行里你排第二（Moro, Gao, Wang, Yu, Hsiung, Ban, Yan…）。这些都支持"你是主要执行者"，但**没有一封我读过的邮件直接写出"由你负责 ATAC-seq 全流程"**，**你 2026-12-06 已确认**：简历可写"主导 ATAC-seq 分析"，你个人工作量 70% 以上，所以是 Nat Immunol 第二作者；已在 `CV_master.json` 新增素材 `mia_atac`（原文件备份为 `CV_master.before_mia_atac_20261206.json`，未改动任何现有 CV 版本）。

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| 小鼠 Treg 转录组与染色质（RNA-seq + ATAC-seq，IL-2R 信号时间过程） | 邮件主题：Moro et al_Experimental procedures、STAR methods、Mouse Treg Gene Expression manuscript、ASPIRE IPA and PCA、metadata for GEO（GSE161158）、GEO Submission | 分析合作者；作者行第二位（Moro, Gao, Wang, Yu, Hsiung, Ban...）；负责方法/GEO 提交材料之一 | **Nat Immunol 23(5):802-813（2022）**，Scholar 引用 40；JI 摘要 2020/2022 | E2 + P |
| IL-33 / FP / Combo RNA-seq | 8 样本（PBS、IL-33、FP、COMBO 各 2）：两两全部组合差异分析 + 4 组 ANOVA（2020-08），结果上传 Box `9_IL33-RNAseq` | **本人执行并交付** | 与 iScience 稿相关（推断） | E1 17e2e22bf5d59ed7 |
| ATAC-seq 相关矩阵与数据共享 | 去掉 mIL-2_72h、再去掉 16h 的三套相关矩阵；SLE 4 样本 QC 文件找不到；原始数据约 200 GB 上传需约一周，建议经 BaseSpace 共享 | 执行 | — | E1 17e2e188164da217 |
| 人 Treg/Teff 增殖分子程序 | — | 作者之一 | **iScience 28(6)（2025）**，Moro 等 | P |

### 3.2 Abreu / Burgueño 实验室（IBD；Gastroenterology）

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| IBD 病人肠组织 CD11b 吞噬细胞 RNA-seq（队列 #2，UM 分析；队列 #1 由 Scripps 的 Adrian Reich 分析） | 5 个 "NA" 组织类型样本用 PCA/聚类决定归属；发现重复样本（73、504、98）；J-pouch 样本不归类；ACE2/TMPRSS2：回肠 base mean 4665 vs 结肠 228；炎症使回肠 ACE2 降约 50%（p=0.07）；按用药分层 | **本人执行**（"Gao and James" 分析） | **Burgueño 2020, IBD 26(6):797（ACE2/TMPRSS2）**，引用 211；**Jacobsen 2022, Gastro Hep Adv 1(3):380**；Jacobsen 摘要 2021/2022；Burgueño 摘要 2022 | E1 17e2e1331d5a305b |

### 3.3 Schatz 实验室（淋巴瘤）

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| 775 例 DLBCL：TFRC、GAK 表达 vs 总生存 | 数据来自 EGA（EGAD00001003600，WES + RNA-seq）；Ban 下载（约 100 GB/h，约 50 小时）；你写生存分析代码，两个基因 × 4 个人群（高/中/低风险与全体）共 8 张图；GAK 在低风险组 p=0.027，其余不显著；按 Chen、Ban 意见改为上下 25% 分组、全体病人、log-rank p、加 censoring 标记 | **本人执行**（代码在服务器 `/data/ZG/RNA-seq/Schatz-code`） | **Arumov 等, NanoDox（Cancer Res 81(3):763-775, 2021）**；你在作者行（Gao Z, Ban Y） | E1 17e2e3e1d8977837、17e2e3d6ea00f1f5；P |
| 这一项对应 CV 里 "survival" 经验 | Takeda 版 CV 的 DLBCL 753 例条目与此同源（753 vs 邮件里的 775，**数字不一致，需核对**） | — | — | 见 CV_versions.md |

### 3.4 Briegel 实验室（LBH，乳腺癌）

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| LBH 的 ChIP-seq（H3K27Ac、H3K27me3、LBH，MCF7-LBH 与 HCC1187）与 RNA-seq 交叉比较 | 2020-05 申请 5 项服务；2020-06-30 交付 list-1（MCF7 与 MCF7-LBH 的 H3K27Ac、H3K27me3 比较，含公共数据 GSE31755）；2020-10-04 交付 6 个 DE×Ac×me3 交集 CSV；2020-10-13 交付 9 张 Venn 与公共基因名；2020-10-21 交集过小改用 RNA-seq∩(me3 或 Ac) 做 IPA | **本人执行并写方法** | LBH 稿：原计划 8/31 投 Nature Communications，2021 年转 Cancer Cell（CANCER-CELL-D-20-00636）；bioRxiv 2021.01.29.428659（Garikapati 等） | E1 17e2e1a07b372d98、17e2e21a750667de |

### 3.5 胰腺癌 / Merchant、Banerjee、Dosch 一线

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| #140 Nagathihalli：CREB 信号，胰腺癌 RNA-seq（2017-04） | 收费 $1000 + $500 | Ban / Gao | 与 Nagathihalli 相关论文（具体哪篇我没核对） | E1 清单 |
| Calpain 测序通路分析（2020-10，Mehra / Merchant） | 小鼠细胞系 EV(4,5,6) vs KO(7,8,9)，EV vs K84(1,2,3)；要求对细胞黏附、整合素、MMP、侵袭、AKT/mTOR/PI3K/MAPK、凋亡、细胞周期做 IPA + GSEA | 被点名请求（Zhen、James） | — | E1 17e2e16c618d6c92 |
| 公开稿 | Dosch 等 MCT 2021（IL-1/IL-6/STAT3，引用 65）；Gupta 等 Cancer Res 2021（L-2HG，引用 111） | 作者之一 | **P** | P |

### 3.6 Slingerland 实验室（表观药物、EZH2）

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| #189 Miyoung Shin（EZH2） | 8 样本，EPZ5687 vs DMSO、shEZH2 vs shScram；EZH2 canonical 737 / non-canonical 597 / 交集 610；TRANSFAC/IPA/GSEA；MEME motif（GitHub `Miyoung_Motif`、`MEME-Motif-Analysis`） | 分析团队；仓库代码 `ZG1.Rmd` 署名 Zhen Gao | 2019 年 EZH2 论文（Hari） | E1；G |
| #202 Manuel Picon-Ruiz | E1/E2 处理样本 RNA-seq（GitHub `RNA-seq-Manuel_Picon_Ruiz`） | Gao / Ban | — | E1；G |

### 3.7 Ho（David）实验室（翻译机器；eIF4E / eIF5B）

| 项目 | 内容 | 证据 |
| :--- | :---: | :---: |
| #130 stress-specific translation machineries RNA-seq（2017-04 完成，$1500） | GitHub `MEME-Motif-Analysis`（5'UTR 序列、eIF5B pSILAC、SMC1 summit 序列、MEME + FIMO，含 motif 命中比例 up 44.4% / no change 2.4% / down 7.9%）。**把 MEME 项目归到 David 是推断**。另有转发件 "Differential Requirements for eIF4E Dose in Normal Development and Cancer（David Ho）" | E1 清单 + G |

### 3.8 甲基化 / 方法学（Lily Wang 组）

| 项目 | 内容 | 我的角色 | 发表 | 证据 |
| :--- | :---: | :---: | :---: | :---: |
| 胃癌甲基化签名（Goel / Kandimalla / Izumi） | 17,754 个 p<0.05 探针；要求用 β 值而非 M 值、delta-β>0.15、再 LASSO/SVM | **做过一轮初始分析**（2017-06-01 与 Lily 的结果不一致，之后样本集被修正）；后续抄送。详见 [Miami_methylation_projects_summary_cn.md](Miami_methylation_projects_summary_cn.md) | Izumi 等 Gastroenterology 摘要 2018（"Methylation-Based Nomogram Predicts Recurrence in Gastric Cancer"） | E1 17e2e6a99d8b577d；P |
| DMR 方法评估 | `getClusters`（Bumphunter / LASSO / comb-p）、`DMR-comparison`（comb-p，论文稿 2018-02-26 v2、Table 3） | 运行 comb-p、对 50 组训练/测试数据计时、补全 Table 3 运行时间表（已读 3 个脚本）；方法设计不是你做的 | **Mallik 等 Brief Bioinform 20(6):2224（2019）**，引用 137 | G；P |
| coMethDMR | — | 作者之一 | **Gomez 等 NAR 47(17):e98（2019）**，引用 46 | P |
| RRBS 的 Bismark 流程（Xue Xiao） | 约 2019 年：她给你一份流程纸片，你们讨论，你在纸上做了批注 | **只是学习，没有亲自跑过**（你口述）；**不计入工作经历**，不写进简历 | — | 用户提供的纸片照片 + 口述，见 methylation 总结 §7 |
| PathwaySplice | — | 作者之一（第三位） | **Yan 等 Bioinformatics 34(18):3220（2018）** | P |

### 3.9 其他线索（只见主题行，E2）

survival analysis + TCGAbiolinks 提问、"The concordance score / mutation burden data"、"STAT5 binding sites analysis"、"Focus Array"、"correlation matrix_IPA"、"GSEA heatmap"、"RNASeq data (Danny Yakoub)"、"dms analysis"、"RF example"、"stacked chart code"、"chipseq pipeline ×2"、"WES pipeline"、"ChIP-Seq data analysis_021020 + Guy Leclerc"、"another R package for annotating ranges"、"Splicing project-Peng Zhang"。

## 4. 同行评审与服务（邮件主题）

| 期刊 / 稿号 | 日期 | 证据 |
| :--- | :---: | :---: |
| Bioinformatics BIOINF-2018-2693.R1（审稿提交与决定） | 2018–2019 | E2 |
| Bioinformatics BIOINF-2020-0036.R1（Review Revision Request / Decision） | 2020 | E2 |
| PLOS ONE PONE-D-18-30565（邀请与致谢） | 2018 | E2 |
| Statistical Methods in Medical Research SMM-18-0411（邀请与决定） | 2018 | E2 |
| 后续（Biogen 时期以后）：Bioinformatics BIOINF-2021-2284.R1（Houston BBB 预测） | 2022-03 | E2 |

CV_master 已列 12 个审稿期刊，与此一致。

## 5. 与 CV 的差异和注意点

1. **DLBCL 样本数**：Takeda v8 CV 写 753 例；邮件原文是 "775 DLBCL cases"（2019-10-11 Artie 的请求）。**你 2026-12-06 解释**：临床数据常有重复和缺失，775 是申请时的数字、753 是清洗后进入分析的数字（用户说明，我没回原始表核对 753 的口径）。简历可写 "700+ patients"（两者都成立）；Short form 已采用（母版条目 `mia_survival_dlbcl_s2`）。
2. CV 中的 "IBD 病人 RNA-seq 含 SARS-CoV-2 入口基因" 与邮件吻合；"COVID-19 病人队列" 无证据（已在 v13 删除）。
3. 邮件里 Judith 明确说队列 #2 "the RNA seq is from UM analysis done by Gao and James"——可作为你在 IBD 稿中分析角色的直接证据。
4. Moro 稿（Nat Immunol 2022）与 PNAS 2022（Stelekati 等，miR-29a）里你是作者之一，Scholar 引用 40 与 32；你在 Moro 稿作者行第二位。
5. Core 的收费/免费/基金预备标记（2018-03-22 清单）可用于说明你们是服务型 Core，而不是课题组科研人员。

## 6. Miami 期发表对照（CV_master 的 Miami 相关条目 + Scholar）

| 年份 | 论文 | 刊物 | Scholar 引用 | 对应项目 |
| :--- | :---: | :---: | :---: | :---: |
| 2018 | PathwaySplice | Bioinformatics 34(18) | 4 | §3.8 |
| 2019 | DMR 方法评估 | Brief Bioinform 20(6) | 137 | §3.8 |
| 2019 | coMethDMR | NAR 47(17) | 46 | §3.8 |
| 2020 | ACE2/TMPRSS2 in IBD | IBD 26(6) | 211 | §3.2 |
| 2021 | NanoDox | Cancer Res 81(3) | 35 | §3.3 |
| 2021 | L-2HG | Cancer Res 81(15) | 111 | §3.5 |
| 2021 | IL-1R 抑制 | Mol Cancer Ther 20(11) | 65 | §3.5 |
| 2021 | LBH（bioRxiv；投 Cancer Cell） | bioRxiv | 3 | §3.4 |
| 2022 | Treg 染色质 | Nat Immunol 23(5) | 40 | §3.1 |
| 2022 | miR-29a | PNAS 119(17) | 32 | 作者之一，邮件未读 |
| 2022 | 难治性 IBD 的固有层吞噬细胞图谱（Lamina propria phagocyte profiling） | Gastro Hep Adv 1(3) | 18 | §3.2 |
| 2023 | p53 蛋白加合 | Cell Reports 42(1) | 13 | ChIP-seq GEO 邮件线（2022-12） |
| 2025 | 人 Treg | iScience 28(6) | 1 | §3.1 |

## 7. 后续建议（均需你确认，我没有改任何 CV 文件）

1. 核对 DLBCL 753 / 775。
2. 把 §3 中的"本人执行"几项（LBH、Schatz、IL-33、IBD 样本归类、剪接）改写成 3–5 条简历要点候选，放进 `CV_master.json` 的 Miami 段；需你先点头。
3. 决定哪些邮件要读正文：见 §8。

## 8. 没读的邮件清单（E2，约 60 封）

全部在 biology.gao@gmail.com，搜索 `Fw:` 或 `med.miami.edu` 即可列出，均为 2022-01-06 转发。主题已在 §1、§3.9、§4 里归类；**没有逐封读正文**，也没有打开任何附件。
