# 支撑 Takeda Data Scientist 申请的过往项目整理（按 JD 对照）

> 整理日期 2026-12-05。**目的：把已有的工作系统整理出来，供 CV 与面试取材；不是核对记忆。**
> 内部文档，客户项目一律匿名（只写类型和编号）。
> **本文件不含任何账号、密码；** 邮件里出现的数据库登录信息未抄录。

## 0. 证据分级（每条项目都标）

| 级别 | 含义 |
| :--- | :---: |
| **A** | 邮箱 biologygao@gmail.com 里的邮件正文已读（uid 见 `Survival/Miami/emails_index.tsv` 或下文） |
| **B** | 母版 `CV_master.json` 的 `evidence`、已列入发表列表、或本机项目目录 |
| **C** | 仅凭邮件标题，正文未读 |

**所有邮件附件和内嵌图都没有读**（需 IMAP 凭据，被权限拦截）。因此每项的"结果"只写正文里读到的；图表、HR、p 值在附件里的一律标"附件未读"。
**"发表状态"来自母版发表列表；邮件只证实到稿件通知为止。**

## 1. JD 要求 → 最强支撑项目

| JD 要求 | 最强支撑 | 级别 | 说明/缺口 |
| :--- | :---: | :---: | :---: |
| 患者层面临床数据的统计/ML | P1 DLBCL 753 例、P2 TCGA 胰腺癌 177 例、P7、P8 IBD 与息肉人群数据 | A | 都是真实患者数据；P1 带总生存期与删失 |
| time-to-event（生存分析） | **P1、P2、P3** | A | P1 以 TFRC/GAK 表达四分位分层比较 OS；P2 用 OS/DFI/DSS/PFI 四终点；方法咨询邮件见 P2 |
| 受监管数据的合规使用 | P1（EGA 受控访问数据集）、Miami 医院环境 | A / 口述 | P1：数据来自受控访问库，访问凭据由合作方申请；HIPAA 为培训，不是合规项目负责人 |
| 端到端建模项目 | BBB 药物通透性预测（C 节，*Bioinformatics* 2017）、P1、P2 | A / B | BBB 是完整 ML 建模并有已发表论文 |
| Python/R + SQL + Git | 全部 Miami 项目为 R/Bash 管线；Athenomics 为 Python/R | B | SQL 为口述，无项目级证据 |
| 混合效应、Bayesian、因果推断 | 无项目证据 | — | 简历只写 working knowledge，不写做过项目 |
| 组学（WGS/WES/RNA/表观） | P4–P7、P9–P12；E 节 | A / B | WGS：Athenomics 多个项目；WES：P9、P10 |
| NLP / 生成式 AI | E 节 Athenomics LLM agent 环境 | B | 是 agent 工作流，**不是** embedding/向量检索/RAG；无此类项目证据 |
| GxP / 21 CFR Part 11 / CDISC / OMOP | 无 | — | 无证据，不写 |
| AWS / MLOps | Biogen 全部分析在 AWS | B | 口述；无模型版本管理/监控项目 |

## 2. 项目清单

### A. Miami 时期（Sylvester BBSR，2016-10 至 2021-12）

#### P1. DLBCL 患者 RNA-seq 与生存：TFRC / GAK 表达 ｜ 2019-10 至 2020-07 ｜ 级别 A
- **请求方**：Artavazd Arumov（PhD 学生，论文第一作者）、Jonathan Schatz, MD（PI）。**参与**：Yuguang Ban、Xi Steven Chen、Lily Wang。
- **数据**：EGA 受控访问数据集（EGAD00001003600）下载约 100 GB/h；775 例 RNA-seq，其中 753 例有基因组风险分组（高 300、低 218、中 235），22 例无分组被单列出来；总生存期（年）与删失状态。
- **你做的**：对 TFRC、GAK 两个基因，分别在"全体、高危、中危、低危"四类患者内按表达量分四分位，只比较最高与最低分位，共 8 个比较；2020-01 复现并交付原始/归一化计数；2020-07 应请求用 SurvExpress 的"最大化风险组"方法重新建模，并核对 n 值（376 与 775 的差异来自舍去中间两个分位）；还按 GCB / ABC / 未分类亚型分层。
- **结果（邮件正文）**：全体患者中两个基因均不显著；GAK 在中危组显著，TFRC 在高危组显著（2019-11-07）。后续应对审稿一致性问题再建模。
- **发表**：Arumov 等，*Cancer Research* 2021;81(3):763-775（Optimized doxorubicin chemotherapy for DLBCL exploits nanocarrier delivery to transferrin receptor）。稿件 2020-07-29 发给全体作者。你为共同作者（母版发表列表）。
- 邮件：`17e23d62581f2214`（主线）、`17e2e3d6ea00f1f5`。

#### P2. TCGA 胰腺癌基质（stroma）亚型分组与生存 ｜ 2020-08 至 2021-05 ｜ 级别 A
- **请求方**：Austin Dosch。**参与**：Ban、Wang、Chen；终稿通讯作者 Nipun Merchant。
- **数据**：TCGA-PAAD，185 例，177 例有 stroma score；FPKM。
- **你做的**：按 Yeh 等基质签名（F5_ActivatedStroma 与 F13_NormalStroma 各取前 50，合并 97 个基因）聚类分 3 组、PCA、两两差异；改用 xCell stromascore 高低 25% 分位比较；IPA、GSEA；生存终点 OS/DFI/DSS/PFI 的 KM 图（`clinical_patient_with_stroma_score.csv`）；向 TCGAbiolinks 作者与同事核实生存列的选择（TCGA-CDR，PMID 29625055）。
- **结果**：差异表达和通路结果在邮件里只有请求方的口头反馈（IL6、IL1R1 在高基质组富集，CXCL8/CXCL1 未富集）。**生存结果在附件里，未读。**
- **发表**：Dosch 等，*Mol Cancer Ther* 2021;20(11):2280-2290。你的作者贡献（稿件系统 CRediT，邮件 2021-08-10）：Data curation、Formal analysis、Visualization、Methodology。
- ⚠ 这份稿件里是否收录了上面这批分析，邮件没有逐条对应，**是推断**：同一项目、同一时期、同一请求人。
- 邮件：`17e2daf930fb1c28`、`17e2e1d6860a775e`、`17e2e1c0a4ba2b41`、`17e28a712f1174e6`。

#### P3. 胰腺癌缺氧代谢物 L-2HG ｜ 2020–2021 ｜ 级别 A（仅稿件通知）
- 通讯作者 Sulagna Banerjee；Ban 同为共同作者。你的 CRediT：Data curation、**Software**、Formal analysis（邮件 2021-05-05）。
- **发表**：Gupta 等，*Cancer Research* 2021;81(15):4001-4013。
- 分析的具体内容（数据类型、方法）邮件里没写，**不能展开**。邮件：`17e2daddfab6eb36`。

#### P4. LBH 与三阴性乳腺癌（TNBC）干性 ｜ 2020-06 至 2021-07 ｜ 级别 A（仅稿件通知）
- 通讯作者 Karoline Briegel；Joyce Slingerland、Deukwoo Kwon、Ban、Chen 等。你的 CRediT：Data curation、Formal analysis。
- 稿件经历：2020-06-02 投 *Cancer Cell*（CANCER-CELL-D-20-00636）；2021-07-01 以新标题投 *Cancer Research*（CAN-21-2075）。母版状态仍为"Submitted to Cancer Cell"，**邮件没有接收/发表证据**。
- 另有 GEO 登记（标题级，C）：GSE151206、GSE163946 联系人变更、LBH 细胞系 GSEA。邮件：`17ac5b67d275bdc0`、`17e28d2e9d4123e2`。

#### P5. Treg 的 IL-2 受体信号、转录与染色质重塑（ATAC / ChIP / RNA-seq） ｜ 2020–2022；续篇 2025 ｜ 级别 A
- **请求方**：Alejandro Moro；通讯作者 Thomas Malek（系主任）。**参与**：你、Lily Wang、Aixin Yu、Sunnie Hsiung、Ban、Corneliu Sologon、Chen、Aimin Yan。
- **你做的**：ATAC-seq 处理与 motif 分析；峰注释的启动子定义取 TSS 上游 1 kb（采用 goldmine 默认），合作者认为偏短，要求写入 Methods 并给出依据（2020-10）。
- **稿件历程**：2021-02-26 *Immunity* 未送审退稿；2021-03 改投 *Nature Immunology*。
- **发表**：Moro 等，*Nat Immunol* 2022;23(5):802-813；续篇 *iScience* 2025（已接收，母版）。
- 邮件：`17e2dc164fa240b3`、`17e2e145f15dcb5c`。

#### P6. CD8 T 细胞耗竭与 microRNA-29a ｜ 2021 ｜ 级别 A（仅稿件通知）
- Stelekati 等；PNAS 2021-05-17 要求修改，你为通知收件人。**发表**：*PNAS* 2022（DOI 10.1073/pnas.2106083119）。你的具体分析内容邮件里没写。邮件：`17e2da59b49b85e3`。

#### P7. 肠道 CD11b 免疫细胞 RNA-seq（IBD / COVID 入口分子） ｜ 2020-03 起 ｜ 级别 A
- **合作者**：Judith Pignac-Kobinger、Maria Abreu, MD（科室主任）、Juan Burgueno、Gillian Jacobsen；你与 Ban 做队列 #2 的分析（CD / UC 患者 CD11b 富集 RNA-seq），队列 #1 由外部 Scripps 生物信息人员做。
- **你做的**：组织类型缺失样本（NA）的归类——用 PCA 和全基因聚类判断，73_S45 与 73-r_S62 为同一患者重复样本、回肠袋；炎症与药物分层的 ACE2/TMPRSS2 比较；多次因样本表变更重跑比较。
- **结果（邮件正文）**：回肠 ACE2 基线均值远高于结肠（4665 对 228）；回肠炎症时 ACE2 下降约 50% 但不显著（p=0.07）；结肠无变化（倍数 1.2，p=0.25，padj=0.43）。
- **发表**（对应关系为推断）：Burgueno 等，*Inflamm Bowel Dis* 2020;26(6):797-808；Jacobsen 等，*Gastro Hep Advances* 2021 及 *Gastroenterology* 摘要。邮件：`17e2e1331d5a305b`。

#### P8. 十二指肠腺瘤：公共人群数据挖掘（Abreu 实验室） ｜ 2021-02 至 2021-08 ｜ 级别 A
- **请求方**：Juan Burgueno, DVM, PhD；**参与**：Ban、Pignac-Kobinger、Wang。目的：用人类公共数据印证小鼠模型中环境因素与腺瘤的关系。
- **你做的**：3 个 GEO 数据集的取舍与清洗——GSE94919（RNA-seq，7 例配对，息肉 10 个）、GSE102208（芯片，4 对）、GSE111156（12 例 FAP 十二指肠癌）；多息肉样本的选择规则（按肿瘤纯度，最终以终点未受累组织为对照）；息肉对照差异分析；GSEA（Hallmark、C2_CP、C6 癌基因集）；IPA；2021-08-28 交付方法摘要供论文 Methods。
- **结果**：交付差异表、GSEA 与 IPA；邮件里没有生物学结论。
- **发表**：可能对应 Burgueno 等 *Gastroenterology* 2022 摘要（Sa1146，微生物与胆汁酸促进十二指肠腺瘤）——**主题吻合，邮件未证实**。邮件：`17e289f4b8a2f46a`。

#### P9. 子宫内膜癌 WES：良性/低级别/高级别与阴道拭子一致性 ｜ 2019-07 至 2019-09；流程文档 2019-10 至 2020-09 ｜ 级别 A
- **合作者**：Sophia George, PhD；**Matthew Schlumbrecht, MD**（妇科肿瘤，邮件中唯一确认的合作医生）；Ban、Wang、Chen。
- **你做的**：GATK4 Mutect2（panel of normals、无对照、配对肿瘤-正常三种策略）、ANNOVAR、maftools；个体与分组汇总图表；拭子与组织的 Jaccard 一致性；突变负荷（突变基因数、非同义突变数）及 t 检验；你的流程文档 `Cancer_wgs_wes/Miami/Analysis_WES-matched-normal-2020-09-09.md`。
- **结果（邮件正文）**：一致性 良性 0.332、低级别 0.109、高级别 0.087（随进展下降）；低/高级别突变负荷 t 检验无显著差异。
- **发表**：未找到证据；2019-09 邮件提到合作者正准备 9 月 17 日截止的摘要。邮件：`17e2e4247a8fe9e9`、`17e2e42d647409dd`。

#### P10. Tumoroid（类器官）WES ｜ 2020-09 至 2020-12 ｜ 级别 A
- **请求方**：Ban、Chen；交付 `Williams_WES/` 与 `1_Summary_of_result.docx`。汇总表只计 8 类编码/剪接位点变异；按请求补 FilterMutectCalls 参数文档与 norm-lod / tumor-lod 列。**发表**：无证据。邮件：`17e2de9e29f56448`、`17e2e1f1096abd7d`。

#### P11. maftools oncoplot 指导 ｜ 2021-09 ｜ 级别 A
- Deukwoo Kwon 的突变数据，PI 要顶部和右侧带频率柱的图；你推荐 maftools 并给出教程。邮件：`17e2892688907643`。

#### P12. 外周/肿瘤甲基化风险分组签名（外部合作） ｜ 2017-06 ｜ 级别 A，**你的角色未确认**
- Baylor Scott & White 的 Ajay Goel 团队（Raju Kandimalla、Daisuke Izumi）与 Lily Wang；你在抄送中。外方要求用平均 β 值而非 M 值报告差异：高/低风险组 17,754 个探针 p<0.05，再按 Δβ>0.15 筛选，之后用 LASSO/SVM 建最终模型。邮件：`17e2e6a99d8b577d`。
- 与已发表的甲基化方法论文（coMethDMR 2019、Malek 2019）的关系：**邮件未证实**。

#### P13. 可变剪接项目（Peng Zhang） ｜ 2017-07 ｜ 级别 A
- Ban 交给你的任务：对 2015 年 185 个基因、2016+2017 合并 95 个基因（rMATS + DEXSeq 的交集）做五类剪接事件汇总表/图、DEXSeq 单基因图，随后取序列跑 MEME 找共同 motif。**结果和发表：邮件无**。关联：PathwaySplice（*Bioinformatics*/R 包，2018，母版）。邮件：`17e2e683fbf6f22b`。

#### P14. 其他 Miami 已读线索
| 项目 | 邮件 | 事实 |
| :--- | :---: | :---: |
| 树突状细胞疫苗试验 RNA + 生存（同事 Feng Miao） | `17e2e155c60fcf59` | 8 例两时点 RNA，5 例治疗、3 例筛选失败；对方做了随机生存森林和按聚类分组的 KM；**邮件里无你的回复，不能算你做的** |
| GSE161158 患者生存信息（DFS 时间与事件）补充 | `17e2db996d5366c2` | Chen 请 GEO 为该数据集样本增加 DFS_time / DFS_event 两列；你在抄送；2021-04 |
| 标题级线索（C，未读正文） | `emails_index.tsv` 的 `D_*` | Schatz 之外的 Bedogni、Nagathihalli、Yakoub、Dunfa、Calpain（Nipun）、SLE ATAC、Karoline ChIP-seq 等 |

### B. 方法与软件发表（Miami）
| 工作 | 参与者 | 发表 |
| :--- | :---: | :---: |
| PathwaySplice：可变剪接无偏通路分析 R 包 | Aimin Yan、Ban、**Gao**、Chen、Wang | *Bioinformatics* 2018（母版，B） |
| 监督方法识别差异甲基化区域的评估 | Malek、Odom、**Gao**、Gomez、Chen、Wang | *Brief Bioinform* 2019（母版，B；页码待核） |
| coMethDMR | Gomez、Odom 等、**Gao**、Wang | *Nucleic Acids Res* 2019（母版，B） |

### C. 更早的职位（级别 B，来自母版与发表列表）
| 项目 | 时间 | 参与者 | 结果/发表 |
| :--- | :---: | :---: | :---: |
| **血脑屏障通透性预测（以药物临床表型而非理化性质）**，CWRU AI 药物发现中心 | 2015-07 至 2016-07 | Yang Chen、Xiaoshu Cai、Rong Xu | *Bioinformatics* 2017;33(6):901-908；"首创"为用户断言、未做文献检索 |
| 胶质母细胞瘤精准医疗：人类疾病基因组与小鼠表型 | 同上 | Chen、Gao、Wang、Xu | *BMC Genomics* 2016 |
| 小分子诱导转录谱用于 IBD 药物发现 | 同上 | Cai、Chen、Gao、Xu | AMIA 2016 |
| AAV 基因治疗优化、长读长 NGS 分析，UMass Horae 基因治疗中心 | 2015-02 至 2015-07 | Guangping Gao 团队 | *Mol Ther* 2017（Xie 等，短 DNA 发夹引导…） |
| miRNA 靶点筛选与标志物，WashU | 2010-08 至 2012-04 | Xiaowei Wang 团队 | *RNA* 2013（Jiang）、*NAR* 2011（Nelson） |
| 天然产物诱导肿瘤衰老，Nevada Cancer Institute | 2008-07 至 2010-07 | C. Wilson Xu 等 | *BBRC* 2011 ×2 及更早论文 |

### D. Biogen（2022-01 至 2023-10）｜ 级别 B
- 神经退行性疾病新化合物的 on/off-target 与 PK/PD；基因治疗引起的可变剪接评估；批量/单细胞 RNA-seq、蛋白质组、多组学整合；全部分析在 AWS 上。
- **发表**：scRNASequest（*BMC Genomics* 2023;24(1)，共同作者）。
- 参与者（母版）：Baohong Zhang（大组负责人）、Dann Huh（日常汇报）。**无邮件证据**（该邮箱无 Biogen 邮件，未检索）。

### E. Athenomics（2026-02 至今）｜ 级别 B，客户匿名
- **WGS**：本机 9 个 WGS 命名的项目目录（编号 2、3、4、13、14、16、29、31、41），类型包括基因编辑验证（敲入、双切）、载体整合验证（5 载体）、WGS 质量与物种/样本身份确认、人源免疫 WGS 等；用户 2026-12-05 明确表示这是丰富的 WGS 经验。
- **其他**：RNA-seq（多个）、scRNA-seq、空间转录组 Visium 试点（发现 Squidpy 未初始化 p 值使 FDR 显著数虚高 20–40 倍等）、五种差异剪接方法的 ENCODE 基准（假阳性本底 0.1%–18.2%）、宏基因组三路线；nf-core 生产管线；LLM agent 环境（skills、hooks、四套测试共 115 条）。
- **发表**：无（咨询服务项目）。

#### P15. 外部 RNA-seq 结果的富集分析与通路可视化（Toborek 实验室） ｜ 2021-06 至 2021-12 ｜ 级别 A
- **请求方**：Oandy Naranjo（Toborek 实验室，生化与分子生物学研究生）；经 Sylvester BBSR 收费服务申请；Ban 接单，你执行。**参与**：Yuguang Ban（负责人）、Deukwoo Kwon（核心负责人，抄送）、Lola Sumner（行政）。
- **数据**：外部公司已做完 RNA-seq，客户只拿到含倍数变化与显著性的 Excel；你们要求并拿到原始 read count（`..._Anno_genes_raw.txt`）。5 组：Control（未感染）、GFP+、Double Negative（DN）、mKO2+、Double Positive（DP）；样本数邮件未给。
- **你做的**：用原始计数重做组间比较；热图加"变化 ≥50%"过滤（你说明理由：一致但很小的变化对多数研究意义不大）；富集分析与 Reactome 层级的 dot plot、enrichment map（折叠节点簇 + 按层级分类）；IPA 通路分析，导出各比较的通路 z-score（正=激活，负=抑制）汇总表和热图；因 IPA 许可不可共享，改为把通路内分子逐个列入 Excel；客户 10-31 改变比较方案（mKO/DP 对 DN/Control，及两者之间），你按新方案补做。
- **结果**：交付了图表与 IPA 汇总（Dropbox 链接）；GFP vs DN 无富集通路（邮件 2021-10-21）；mKO2 vs Control 含氧化磷酸化通路 z=4.768 的示例。生物学结论邮件里没有。
- **发表**：无证据。
- **用在简历上**：可作"对外部 RNA-seq 结果做富集/IPA 并根据客户反馈迭代"的案例；邮件：`17e2860bd049ac6d`（整串转发）、`17e2d66595553895`。

## 3. 本次整理到的、尚未写进简历的材料（建议你决定）
1. **P1 DLBCL 753 例 + P2 TCGA 胰腺癌**：是你"做过 survival"的最强证据。**v8 起 P1 已写入简历**（母版条目 `mia_survival_dlbcl`，v7 及之前只有 P2 `mia_survival`）。
2. 作者贡献的官方表述（CRediT）：P2、P3、P4 邮件里有，可直接引用为"Data curation / Formal analysis / Software"。
3. P8 对公共人群数据的取舍与清洗，对应 JD 的"异构真实世界数据"，目前 CV 里只有概括。

## 4. 这份整理的局限
- 约 200 封转发邮件里只读了约 35 封正文，其余仅标题（`emails_index.tsv` 的 `read_body` 列）。
- 没有读任何附件，所以所有"结果"都只是邮件正文里的文字。
- Biogen 与 Athenomics 部分来自母版与本机目录，未逐项目回到原始产物复核。
