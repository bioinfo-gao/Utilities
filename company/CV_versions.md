# 简历版本索引

> 每次针对某个职位改简历：**新建版本，旧版本一律不动、不覆盖、不删除**。
> 规则和流程见 `job-application` skill（`Utilities/AI_and_Agent/Agent_Assets/skills/job-application/SKILL.md`）。
> 事实母版：`company/CV_master.json`；生成器：`company/cv_tools/build_cv.js`；每个职位一份 `cv_version_<公司>_<职位号>.json`。
> 定稿 PDF 放在 `company/CV/`（用户自己整理的存放处）。

| 日期 | 版本文件 | 针对职位 | 基于哪一版 | 主要改动 |
| :--- | :---: | :---: | :---: | :---: |
| 2026-02-15 | `CV/CV_Zhen Gao_Bioinformatics-Data Science-AI.pdf` | 通用版（用户自己写的原版） | — | — |
| 2026-11-17 | `BMS/CV_Zhen_Gao_BMS_R1608433_20261117.{docx,pdf}`（v1） | BMS Principal Scientist, Translational AI Foundations (R1608433) | 原版 | 新增 Summary 和 Core Expertise（单细胞/spatial 优先）；Athenomics 6 条；各段经历补充要点；发表分成 Selected 6 篇 + Additional 20 篇；删掉 1 条重复，改 1 处拼写 |
| 2026-11-17 | `BMS/CV_Zhen_Gao_BMS_R1608433_20261117_v2.{docx,pdf}` | 同上 | v1 | Summary 从一大段改成 4 条要点 |
| 2026-11-17 | v3：`BMS/CV_Zhen_Gao_BMS_R1608433_20261117_v3.docx` + **`CV/CV_Zhen_Gao_BMS_R1608433_20261117.pdf`** | 同上 | v2 | 审稿期刊改成两栏。**当前有效版**。⚠ 用户 2026-11-17 把 v3 的 PDF 移到 `CV/` 并去掉了 `_v3` 后缀，所以它和 `BMS/` 里的 v1 PDF 同名但内容不同：**以 `CV/` 里的为准** |

**v3 已可从母版重新生成**：`company/Application/BMS/cv_version_BMS_R1608433.json` + `CV_master.json` 经 `cv_tools/build_cv.js` 生成的 PDF，
与 `CV/` 里的 v3 PDF 用 `pdftotext -layout` 比对**逐字相同**（2026-11-17 实测）。旧的 `BMS/cv_build_scripts/` 是 v1–v3 当初的生成脚本，作为历史保留。

## 新做一版的步骤

1. 复制最接近的一份 `cv_version_*.json` 到新公司目录，修改 headline、summary、core expertise 和条目选择。新事实先写进 `CV_master.json`。
2. `NODE_PATH=<装了 docx@9 的 node_modules> node company/cv_tools/build_cv.js company/CV_master.json <版本配置> <out>.docx`，
   再 `soffice --headless --convert-to pdf`，逐页看一遍。
3. 在本表加一行。

## 待用户确认的信息

见 `CV_master.json` 的 `pending_questions`（唯一的清单）。
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205.{docx,pdf}`（v1，4 页） | Takeda Data Scientist, Cambridge MA（**内部人 refer**，JD 在 Gmail 线程 1a246b69339f6cd5） | BMS v3 的结构 | 重写 headline/Summary/Core Expertise：突出患者队列、PK/PD、统计/ML 方法、可追溯与验证；Biogen 以 PK/PD 打头；Selected 发表换成 IBD 患者队列 ×2 + BBB + 两个 R 包 + Nat Immunol + scRNASequest；**JD 要求的 GxP/CDISC/OMOP/SQL/AWS/因果推断等母版无证据，一律未写**。（已被后续版取代） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v2.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v1 | 采纳用户补充：7+ 年医院/癌症中心、HIPAA 培训、临床合作者占半数、病人数据清洗、survival 分析、宫颈癌 WGS 死亡预测研究、SQL、AWS(Biogen)、系统管理员、多 agent 熟练、指导新人、Boston onsite；混合效应/Bayesian/因果只写 working knowledge；GxP/CDISC/OMOP/RAG 仍未写。（已被后续版取代），v1 保留 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v3.{docx,pdf}` | Takeda Data Scientist（内部人 refer） | Takeda v2 | BBB 工作改写为首创：此前模型都用理化性质，本工作用药物临床表型（生物效应）预测，first of its kind（用户断言，未做文献核实）；新增母版条目 cw_bbb_first，旧 cw_bbb 保留供 BMS 版用。（已被后续版取代） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v4.{docx,pdf}` | Takeda Data Scientist（内部人 refer） | Takeda v3 | 删去未被文档证实的『宫颈癌 WGS 预测生存』；新增 mia_wes（据 Analysis_WES-matched-normal 文档：肿瘤 WES 流程，GATK4 Mutect2/ANNOVAR/maftools）。宫颈癌研究待用户邮件确认后再补。（已被后续版取代） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v5.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v4 | 读三封 Miami 邮件正文（Fw: The WES result of William / Fw: WES / Fw: …heatmap with bar plot…）：证实 Tumoroid WES、Mutect2+FilterMutectCalls 参数文档、变异汇总表、maftools waterfall 推荐；新增母版条目 mia_wes_v5（mia_wes 保留）。**邮件里没有宫颈癌/生存预测/队列规模/分组/合作医生**（收件人均为生物统计教员），故仍未写；附件与内嵌图因 IMAP 取件被权限拦截未读。（已被后续版取代） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v6.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v5 | 用户 1205 更正记忆：**可写 WES、survival、近一年≥5 WGS**，宫颈癌 WGS 死亡预测不写（邮件无证据，用户确认记忆有误）。新增母版条目 mia_survival（TCGA-PAAD 四终点 KM，据邮件）、ath_wgs（本机 9 个 WGS 命名目录）；Summary 第 2 条补一句。邮件整理见 `Utilities/Bioinfo/Survival/Miami/`。（已被后续版取代），v5 保留 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v7.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v6 | 用户 1205 指示：WGS/WES 写成『丰富经验』而不是『至少 5 个』：新增母版条目 ath_wgs_v7，Summary 与 Core Expertise 改措辞。（已被 v8 取代），v6 保留。配套：`Takeda/Takeda_supporting_projects_inventory_cn.md`（按 JD 对照的支撑项目整理，含时间/参与者/结果/发表状态/证据级别） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v8.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v7 | 用户同意：新增 DLBCL 生存分析条目 mia_survival_dlbcl（753 例，Cancer Res 2021）；WES 条目缩短为 mia_wes_v8（事实同 v5），移除与 mia_clinical 重叠的 mia_multiomics 以保持 4 页。（已被 v9 取代），v7 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v9.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v8 | 据 GitHub 仓库 Splicing_temp（Biogen 工作，幻灯片/脚本文字已读，结果表未复核）：Biogen 新增 bio_ot_splice（剪接调节剂脱靶评估，300+ RNA-seq 样本）、bio_splice_tools（rMATS/LeafCutter/MAJIQ 流程）；移除 bio_bulk_sc、Miami 的 mia_partner 以保持 4 页。整理见 `Biogen_projects_inventory_cn.md`。⚠ 流程署名与分析负责人身份待用户确认。（已被 v10 取代） |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v10.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v9 | 新增 Biogen bio_hiring（用户口述：全程参与招聘，新员工在自己小组，五位主要面试官之一）；bio_ot_splice 再缩短；移除 cw_adme 以保持 4 页。（已被 v11 取代），v9 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v11.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v10 | 摘要第 2 条去掉重复的 whole-exome 表述。（已被 v12 取代），v10 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v12.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v11 | 摘要去掉 “(TCGA pancreatic cancer cohort)”；Miami 生存条目改 mia_survival_v12，写明 public TCGA data。（已被 v13 取代），v11 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v13.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v12 | 邮件核对后全文去掉无证据的 “COVID-19 病人队列”（摘要、技能栏、Miami 条目 mia_clinical_v13）；Miami 癌症数据改为 WES（非 WGS）；IBD 为病人 RNA-seq，含 SARS-CoV-2 入口基因表达。（已被 v14 取代），v12 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v14.{docx,pdf}`（4 页） | Takeda Data Scientist（内部人 refer） | Takeda v13 | 用户指出 decision table 箭头式写法不像 CV：Core Expertise、摘要第 4 条、Athenomics 条目（ath_decision_table_v14）改为普通表述。（已被 v15 取代），v13 保留。 |
| 2026-12-05 | `Takeda/CV_Zhen_Gao_Takeda_DataScientist_20261205_v15.{docx,pdf}`（3 页，已渲染 PNG 看过第 1、3 页） | Takeda Data Scientist（内部人 refer） | Takeda v14 | 用户要求：摘要首词加粗；去掉 time-to-event；审稿期刊三栏且 Journal of→J.；压到 3 页：发表合为一个列表（相关的在前）、作者超过 5 人时只列前 3 位和本人、发表 9pt/正文 10pt、页边距缩小、间距压紧。26 篇发表一篇未少。生成器 build_cv.js 新增可选项，v14 及更早版本仍可原样重生成（实测 v14 仍为 4 页）。**当前有效版（Takeda）**，v14 保留。；（同版微调：摘要第 1 条改为 “PhD data scientist with 10+ years of translational analytics experience” 加粗；审稿期刊三栏按最长名称分配宽度，12 个期刊名均不换行。） |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_20261206.pdf`（**2 页，当前有效版**；docx 与配置在 `ShortForm/`） | 通用版，不针对具体职位 | Takeda v15 的素材，重新取舍 | Summary 与 Core Expertise 合并为 5 条一行要点；各段经历 4–6 条（用 `*_s` 缩写条目，事实同源）；早期三段（UMass/WashU/Nevada）各压成一段；发表只列 14 篇精选 + Google Scholar 链接；审稿期刊合成一段；新增 `mia_atac_s`（主导 ATAC-seq，用户 1206 确认）。**故意不写**：DLBCL 病例数（753 vs 邮件 775 未核对）、空档期 2023-10→2026-02（待用户决定）、Moro iScience 2025 / Garikapati 投稿中 / Brief Bioinform（页码待核）。生成器 `build_cv.js` 新增可选项 `summary_title`、`core_expertise` 可省、`inline`、`selected_only`、`publications_footer`、`reviewer_inline`；已验证用新生成器重建 Takeda v15 文字逐字相同。备份：`CV_master.before_shortform_20261206.json`、`cv_tools/build_cv.before_shortform_20261206.js` |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_20261206_v2.pdf`（2 页） | 通用版 | Short form v1 | 只改审稿期刊为三栏；CWRU 起另起一页避免条目被页底切开。**取代 v1 `CV_Zhen_Gao_ShortForm_20261206.pdf`（v1 保留，不删）** |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_OmicsAI_20261206.pdf`（2 页，**当前有效版**） | 方向 A：Omics Data Analysis with AI | Short form v2 | headline/Summary 改为组学与方法学、AI agent 工作流在前；Athenomics 的 agent、WGS、剪接基准与空间排在前；Biogen 以剪接调节剂与流程为主；Miami 以 ATAC-seq 主导、WES、方法学为主；发表偏方法与组学 13 篇 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_PatientDataAI_20261206.pdf`（2 页，**当前有效版**） | 方向 B：Patient Data Science with AI | Short form v2 | Summary 突出病人队列、肿瘤测序、生存分析、药物 ML、HIPAA；Miami 以临床环境、IBD 队列 RNA-seq（新增母版 `mia_ibd_s`，证据邮件 17e2e1331d5a305b）、TCGA 与淋巴瘤生存（`mia_survival_dlbcl_s`，不写病例数）、WES 为主；CWRU 含 ADME；发表偏临床 13 篇。两个方向版的配置在 `ShortForm/cv_version_ShortForm_{OmicsAI,PatientDataAI}.json` |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_PatientDataAI_20261206_v2.pdf`（2 页，**方向 B 当前有效版**） | 方向 B：Patient Data Science with AI | 方向 B v1 | 淋巴瘤生存条目写 “700+ patients”（母版 `mia_survival_dlbcl_s2`；775 为申请数、753 为清洗后分析数，据用户说明，未回原始表核对）。**取代方向 B v1，v1 保留** |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_20261206_v3.pdf`（2 页，**通用版当前有效版**） | 通用 | 通用 v2 | Scholar 链接改为显示完整网址 `…user=lzzVpQpzfqoC&hl=zh-CN`（可点击且可复制）。v2 保留 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_OmicsAI_20261206_v2.pdf`（2 页，**方向 A 当前有效版**） | 方向 A | 方向 A v1 | 同上，完整网址。v1 保留 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_PatientDataAI_20261206_v3.pdf`（2 页，**方向 B 当前有效版**） | 方向 B | 方向 B v2 | 同上，完整网址。v2 保留 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_20261206_v4.pdf`（**通用版当前有效版**） | 通用 | 通用 v3 | Scholar 网址改为最简形式 `https://scholar.google.com/citations?user=lzzVpQpzfqoC`（去掉 hl=zh-CN）。v3 保留 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_OmicsAI_20261206_v3.pdf`（**方向 A 当前有效版**） | 方向 A | 方向 A v2 | 同上 |
| 2026-12-06 | `CV/Short_form/CV_Zhen_Gao_ShortForm_PatientDataAI_20261206_v4.pdf`（**方向 B 当前有效版**） | 方向 B | 方向 B v3 | 同上 |
| 2026-12-06 | **Short form 定稿清理**（用户指示：微小修改不改版本号） | — | — | `CV/Short_form/` 只保留 3 份、已去掉版本后缀：`CV_Zhen_Gao_ShortForm_20261206.pdf`（通用）、`…_OmicsAI_20261206.pdf`（方向 A）、`…_PatientDataAI_20261206.pdf`（方向 B）；即原 v4 / v3 / v4 的内容。其余旧 PDF 已删（均可从 git 提交 `84f8c1b`、`3873615` 等取回）。上面各行里的 v1–v4 名称现已不存在。以后微小修改直接覆盖同名文件，不加版本号 |
| 2026-12-06 | `CV/Short_form/` 通用版与方向 B（同名覆盖，不改版本号） | 通用 / 方向 B | 同名文件 | 用户指示：删去 Biogen 的 “One of five core interviewers…”（配置去掉 `bio_hiring`；母版条目保留，Takeda v15 未动）。重建后与旧版 `pdftotext` 逐行比对只少这一行，仍 2 页 |
