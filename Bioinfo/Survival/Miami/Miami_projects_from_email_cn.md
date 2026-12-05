# Miami BBSR 时期（2019–2021）项目整理 —— 来源：biologygao@gmail.com 里的转发邮件

> 整理日期 2026-12-05。**原则（用户 2026-12-05 指示）：整理做过的项目，不是证明记忆。**
> 每条只写邮件正文里读到的事实；没读到的写"未读"。**附件和内嵌图一律未读**（取件需 IMAP 凭据，本轮被权限拦截）。
> 邮件索引（uid、日期、标题、是否读过正文、Gmail 链接）见同目录 `emails_index.tsv`（唯一的索引，本文不重复列）。
> 邮件本身是 2022-01-04/06 从 zhen.gao@med.miami.edu 批量转发到本邮箱的，原信日期在 2017–2021。

## A. 含 survival 的项目（已读正文，共 3 项 + 1 项参与未确认）

### A1. TCGA-PAAD 基质（stroma）亚型分组 + 生存差异 ｜ 请求方 Austin Dosch ｜ 2020-08 至 2021-05
- 邮件：`17e2daf930fb1c28`（主线，含 2020-08-17 到 2021-05-04 的全部往来）。
- **你做的**：TCGA-PAAD，185 名患者中 177 名有 stroma score（请求方说明：只取原发肿瘤，排除正常和转移样本）。
  FPKM → 按 Yeh 等的基质签名取 F5_ActivatedStroma 前 50 + F13_NormalStroma 前 50 个加权基因（合并后 97 个）→ 177 人聚类热图，分 3 组 → PCA → 三组两两差异表达（1vs2、1vs3、2vs3）。
  后续按 Austin 提议改用 xCell 的 stromascore 取高/低 25% 分位做差异表达（"Low 为对照 = 1.0 倍"）、IPA 与 GSEA、剔除热图里重复的 TNXB 基因。
- **生存部分**：2020-09-26 你写"有多个终点的生存图：OS、DFI、DSS、PFI"，并给出 `clinical_patient_with_stroma_score.csv`。
  **生存结果本身（HR、p 值、KM 图）在附件里，邮件正文没有，未读。**
- 数据与成果位置（邮件所写）：Box `/Box/20200730_PAADTCGAfiles_FPKM/…`；Dropbox `/Dropbox/BBSR_P/2021/2021-Austin/…`（含 `GSE15471_for_IL1A_probes.csv`）。
- 关于 Austin 的身份：邮件未写职务；文件夹名叫 `Austin_Merchant_…`，**推断**与 Merchant 实验室有关，**未证实**。

### A2. 生存数据获取与端点选择（TCGAbiolinks） ｜ 2020-09-23/24
- 邮件：`17e2e1d6860a775e`。你用 `GDCquery_clinic("TCGA-PAAD","clinical")` 下载临床表，问删失、生存年数、无病生存年数该用哪几列。
- Lily Wang 指到 TCGA Pan-Cancer Clinical Data Resource（PMID 29625055），用其中 OS/OS.time、PFI/PFI.time 并与下载表按样本 ID 合并；
  Tiago Chedraoui Silva 指向 TCGAbiolinks GitHub issue #425；Antonio Colaprico 说计划在 TCGAbiolinks 里加入 OS/PFI/DFI/DSS 四个终点及 KM 与 coxph 森林图的功能。
- 这封邮件是**方法选择的证据**：你实际用 OS/DFI/DSS/PFI 四个终点（见 A1）。

### A3. 四张生存图的评审 ｜ 2020-09-25
- 邮件：`17e2e1c0a4ba2b41`。你把 4 张生存图发给 Lily Wang 和 James Ban 过目；Lily 要脚本，你回复"I used this script"（附件）。
- 图与脚本均为附件，**未读**。图与 A1 的四终点是否为同一批：日期紧邻，**推断是，未证实**。

### A4. 树突状细胞（DC）疫苗临床试验的 RNA + 生存 ｜ 2020-10-21 ｜ **你的参与未确认**
- 邮件：`17e2e155c60fcf59`。是同事 Feng Miao（BBSR）写给 Dr. Chen 的求助，Chen 转给 Ban、你、Xiaodian Sun。
  内容：8 名患者做了两个时间点的 RNA 分析，5 人接受治疗、3 人 screen failure（无生存信息）；
  Feng 已做 random survival forest 变量重要性和按热图聚类分组的 KM 图，认为样本太少、请求支援。
- **邮件里没有你的回复。** 不能写成"你做了这项分析"，只能写"收到过支援请求"。

## B. 与你最初想核对的项目有关的发现（不含 survival）

### B1. 子宫内膜癌（endometrial）WES ｜ 合作者 Sophia George, PhD；Matthew Schlumbrecht, MD ｜ 2019-07 至 2019-09
- 邮件：`17e2e4247a8fe9e9`、`17e2e42d647409dd`。**不是宫颈癌，是妇科肿瘤（子宫内膜）WES。**
- 你做的：低级别/高级别/良性样本的 WES 突变图表；阴道拭子（swab）与肿瘤组织的一致性，定义为非同义突变的 Jaccard 相似度，良性 0.332、低级别 0.109、高级别 0.087；
  突变负荷两种口径（突变基因数、非同义突变总数），低/高级别 t 检验无显著差异（拭子组和组织组均如此）。
- **Schlumbrecht 是医生**（邮件签名：MD, MPH，妇科肿瘤学副教授、妇科肿瘤专科培训主任）——这是邮件里唯一能确认的合作医生。George 是 PhD。
- 附件（图表）未读。分析文档本身见 `/home/gao/Utilities/Bioinfo/Cancer_wgs_wes/Miami/Analysis_WES-matched-normal-2020-09-09.md`。

### B2. Tumoroid（类器官）WES ｜ 请求方 Yuguang (James) Ban、Xi Steven Chen ｜ 2020-09 至 2020-12
- 邮件：`17e2de9e29f56448`、`17e2e1f1096abd7d`。数据 `Williams_WES/DATA/Tumoroid WES`；你交付 `Williams_WES/` 与 `1_Summary_of_result.docx`；
  Ban 追问样本汇总表变异数与注释表不符，你答汇总只计 8 类编码/剪接位点变异；他要求补 FilterMutectCalls 参数文档并在注释表加 norm-lod/tumor-lod 列。
- **"William" 邮件里没说明是谁**。样本条码：4735-SS-1/3/5。

### B3. maftools oncoplot 支持 ｜ Deukwoo Kwon ｜ 2021-09-16
- 邮件：`17e2892688907643`。Kwon 的突变数据，PI 想要顶部/右侧带频率柱的图；你推荐 maftools oncoplot，他回复正合所需。
- 同目录两张图的来源：`waterfall1jpg.jpg` 是 maftools 示例 LAML 数据风格（193 样本，**推断**为教程图），`waterfall2.png` 是论文式 CMML 图（136 患者），均**不是**你的队列。

## C. 其他已读正文的项目（与 survival 无关，仅记录）
| 项目 | 邮件 | 事实 |
| :--- | :---: | :--- |
| 肠道 CD11b 细胞 RNA-seq（IBD/COVID ACE2、TMPRSS2） | `17e2e1331d5a305b` | 与 Judith Pignac-Kobinger、Maria Abreu, MD 合作；队列 #2 为 CD/UC 患者 CD11b 富集 RNA-seq，由你和 James 分析；组织类型 NA 样本的归类用 PCA 与聚类判定；73_S45/73-r_S62 为重复样本 |
| Treg ATAC-seq / 启动子定义 | `17e2e145f15dcb5c` | 与 Alejandro Moro、Thomas Malek 合作；启动子取 TSS 上游 1 kb（采用 goldmine 默认），对方认为偏短，要求写入 Methods 并给出文献依据 |
| 外部 RNA-seq 结果的可视化与富集（Toborek 实验室，Oandy Naranjo） | `17e2d66595553895` | 5 组（未感染对照、GFP+、双阴性、mKO2+、双阳性）；热图加了至少 50% 变化的筛选；IPA 通路图 |
| BBSR 月度工时（TAS）表 | `17a8ee80daed95ea`、`17b66d422b6859dc` | 行政性质，表在附件，未读 |

## D. 没读正文的邮件（仅标题）
共约 40 条，类别：乳腺癌细胞系 LBH 的 RNA-seq/GEO、Schatz 实验室 RNA-seq、甲基化签名（Goel Ajay）、剪接（Peng Zhang）、STAR-Fusion、SLE ATAC-seq、Karoline ChIP-seq、Dunfa 项目、Bedogni/Nagathihalli/Yakoub RNA-seq、Calpain 通路（Nipun）、NanoDox 稿件，以及 MCT / PNAS / Cancer Research / Immunity / Cancer Cell / Bioinformatics 的稿件通知。
**全部在 `emails_index.tsv` 里，`read_body=no`。** 它们只能说明"邮箱里有这个标题"，不能当作你做过什么的证据。

## E. 这次没能找到的
- 宫颈癌、WGS、死亡预测、"Black women"：在已读正文（约 20 封）和标题（约 200 封）里**都没有**。这不等于不存在——可能在附件、Dropbox 或别的邮箱里；**也没有证据说明它存在**。
- 因此 `CV_master.json` 和 v5 简历中**不写**这一项。
