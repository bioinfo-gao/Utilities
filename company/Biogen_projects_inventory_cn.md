# Biogen 时期（2022-01 至 2023-10）工作项目整理（内部，不对外）

> 来源：GitHub 仓库 `bioinfo-gao/Splicing_temp`（2023-10-05 建，2023-10-25 最后推送，2284 个文件、约 1.7 GB，仓库说明 "my_working_code"）。
> 我只在本机临时目录浅克隆后读了：目录结构、`Zhen_Gao/2022_06-28_ZG_tracker.xlsx`、`ZG_award.pdf`、7 份 pptx 的文字（HTT 团队例会 2022-11-21 / 2023-02-01 / 2023-03-13、靶点安全评估 2022-09、SMN2 分析计划 2023-06-21、SMN2 分析 2023-09-14、MAJIQ 组会 2023-06-14、talk2）、`Code-Software/` 脚本的头部。
> **没读**：约 2000 个结果表/图/xlsx 的内容、R/Python 脚本的逻辑（只看了文件名与头部）、PacBio 目录内容、BioRails/Databricks 文档、招聘面试材料。数字都来自幻灯片文字，没有回原始表复核。
> 这些是公司内部材料，**简历里一律写成通用表述**：不写化合物编号、不写内部项目号（TSTxxxxx）、不写同事姓名。

## 0. 证据分级
| 级别 | 含义 |
| :--- | :---: |
| A | 本人制作或主讲的幻灯片/脚本文字已读 |
| B | 仅见于目录名或文件名 |

## 1. 你在 Biogen 的位置（级别 A）
| 项目 | 内容 | 来源 |
| :--- | :---: | :---: |
| 入职 | 2022-01-10；2023-01-10 收到一年服务奖 | `ZG_award.pdf` |
| 部门/职位 | Translational Genomics Science（TDS）；Computational Biologist | `talk2.pptx` 第 1 页 |
| 2022 年工作清单（你为 TB 联系人） | ①Splice Modulator Platform：建立剪接分析流程（长读长+短读长），为内部与外部数据提供剪接分析，支持 RASL-seq；②HTT 小分子剪接调节剂：做局部剪接分析给出脱靶清单（优先级 1，请求方 NDRU 的 Catherine Guardado） | `Zhen_Gao/2022_06-28_ZG_tracker.xlsx` |
| 团队 | HTT：Dann Huh、Catherine Guardado、Joon Lee、Magnus Pfaffenbach、Jessica Hurt；SMN2：另有 Christina Gallo、Ravi Challa（NGS）、Yirui Chen、Somya Negi（TDS）、BioInfoRx 等 | 幻灯片致谢页 |

## 2. 项目清单
#### B1. 剪接分析流程的搭建与运行（rMATS + LeafCutter + MAJIQ） ｜ 2022-02 起 ｜ 级别 A
- **做了什么**：在公司 HPC 上用 qsub 包装脚本分别跑 rMATS、LeafCutter、MAJIQ（`Code-Software/2022-03-02-ZG_verified/` 四个脚本，文件名带 "ZG_model"）；`run.01–06` 串起目录生成、三个工具、master table；`sub.make_master_table_v2.R` 把三工具结果合并成一张表；BAM 来自 DNAnexus 的比对输出。
- **口径**：取三种算法的并集；过滤用 |dPSI|>0.3（LeafCutter 0.2）、校正 p<0.05、MAJIQ 的 P(dPSI)>0.9；你的 SMN2 幻灯片专门解释了三个工具对 "PSI" 的定义不同，导致同一事件数值不同。
- **2023-06-14 组会**：你讲了 "Updated understanding of MAJIQ output"（局部剪接变异 LSV 的分类与坐标，以 HTT 为例）。
- ⚠ **署名问题要你确认**：文件 `sub.biogen_splicing_pipeline_mry_alltools_v3_DHmod.py` 名字显示核心流程可能是同事写、他人修改过；你的包装脚本带 "ZG_model"。简历里我写成"运行并扩展"，不写"从零建立"，除非你确认。

#### B2. HTT 小分子剪接调节剂的脱靶评估（三批 RNA-seq） ｜ 2022-02 至 2023-05 ｜ 级别 A
- **设计**：野生型 iPSC 与 NGN2 神经元（后期加入 SH-SY5Y）；24 小时处理；第 1 批 114 个样本（9 个化合物+DMSO，3 重复），第 2 批 192 个样本（11 个化合物+DMSO，4 重复），第 3 批另有数据（样本数幻灯片未列）；对 3× 与 10× IC50 剂量比较，并与竞争化合物（risdiplam、branaplam、PTC518）对照。
- **你做的**：QC（PCA、MultiQC、剔除低质量样本、剔除第 4 重复后与 3 重复比较）；每个化合物、每个细胞系的差异剪接基因（DSG）数与重叠（Venn/UpSet/热图/化合物聚类）；批间一致性（同一个化合物在 3 批里的脱靶是否重复）；HTT 基因 sashimi 图和 49N 毒性外显子（poison exon）检查，回应"为什么 HTT 没被检出为 DSG"；DSG 与差异表达基因（DEG）的联合解释（NMD 导致的表达下降）；3 重复 vs 4 重复统计功效比较。
- **结果（幻灯片文字）**：化合物按脱靶数排序；找到各剪接增强剂的共同靶点；3× IC50 下 PTC518 的 DSG 数 iPSC/NGN2/SH-SY5Y 为 25/38/27，branaplam 为 23/61/40；约 55% 的脱靶在不同化合物与骨架之间共享；iPSC 与 NGN2 的系统差异得到确认。下一步：临床前安全评估、RASL-seq 引物设计以做低成本筛选。
- **发表**：无（内部）。

#### B3. 脱靶基因的靶点安全评估（与 PCS 合作） ｜ 2022-09 ｜ 级别 A
- Risdiplam 与 branaplam 脱靶按 |dPSI| 排序，用 RASL-seq 结果挑选；候选基因配 sashimi 图，按现有证据分"绿（无安全问题）/黄（不明确）"等级，供临床前安全团队做深入评估。幻灯片：`Target safety assessment - 09282022_ZG.pptx`。

#### B4. SMN2 剪接调节剂先导化合物的 RNA-seq 研究 ｜ 2023-06 至 2023-10 ｜ 级别 A
- **设计**：12 个化合物（含 risdiplam 对照）、DMSO、SMA 患者成纤维细胞 GM09677c 与 SH-SY5Y、4 重复；另有 iPSC 运动神经元数据作参照。
- **分析目标**：①SMN2 外显子 7 包含率（on-target）；②各化合物剂量依赖的 DSG 数与相互重叠（"能做到多低"）；③Homer 的 5′ 剪接位点基序富集（确认 GAGTAAG）；④DEG 与毒性外显子/NMD。
- **你做的**：2023-09-14 主讲分析；3vs3 与 4vs4 两种重复设定的比较（给 Christina Gallo）；DSG 柱图、火山图、dPSI 热图等标准图集；按 Magnus 的要求补 DEG 表。
- **结果（幻灯片文字）**：成纤维细胞里检出的剪接脱靶比已发表的更多；成纤维细胞与 iPSC-MN 之间约 25% 的 DSG 共有；iPSC-MN 约 40% 的脱靶只出现在某一细胞系；脱靶可带错配的基序；risdiplam 的脱靶少于 branaplam；SMN2 外显子 7 在 iPSC-MN 的 dPSI 约 60%（基线约 40%）。
- **发表**：无（内部）。

#### B5. 其他数据与工具线索（级别 B，仅目录/文件名） 
| 线索 | 位置 | 说明 |
| :--- | :---: | :---: |
| TST12145 / TST12188 项目 | `DNAnexus-Splicing-TST12145/`、`TST12188_*.xlsx` | 又一轮剪接分析（Joon 组）与样本表；DNAnexus 上 3 轮运行 |
| HTT/MSH3/FoxM1 分组比较 | `Joon_HTT_MSH3_FoxM1/` | 7 组比较的输入表，未读内容 |
| PacBio 长读长 | `Tools_Pipelines/Pacbio/` | 2022-04 的一张基因表；平台任务里提到"长读长+短读长"，实际做了多少未核实 |
| QuickOmics | `RNAseq-QuickOmics/` | 把 RNA-seq 结果交付到 QuickOmics 展示 |
| LeafViz | `Tools_Pipelines/LeafViz*` | LeafCutter 的可视化 |
| 培训课件 | `Module 1…` | 药物发现培训课件 |
| 招聘 | `Interview Criteria and Questions.pdf`、`interviewed_people.txt` | 已由你确认（见 B6） |

#### B6. 招聘新员工 ｜ 2022–2023 ｜ 级别：用户口述 + 仓库旁证
- 你全程参与招聘过程，新员工分在你的小组（TDS，SMN2 幻灯片致谢页与你并列），你是主要意见的五位面试官之一。日期、岗位名、候选人数未知。简历里写成通用表述，不写姓名。

## 3. 对应 Takeda 岗位（Data Scientist）的程度
| JD 方向 | 可用项目 | 说明 |
| :--- | :---: | :--- |
| 生物标志物/组学 + 统计严谨 | B2、B4 | 多批次、重复数比较、批间一致性、DSG 与 DEG 的联合解释，都是具体的方法选择 |
| 数据与图表交付给跨学科团队 | B2、B3 | 例会、安全评估、化学/生物团队多次迭代 |
| 工具与流程 | B1 | 三算法并集 + 合并表 + HPC 自动化 |
| 临床/病人数据 | 无 | 全部是细胞系；不要写成病人数据 |

## 4. 已加入简历的内容（v9）
见 `CV_versions.md` 的 v9 行；新增母版条目 `bio_ot_splice`、`bio_splice_tools`；两条都通用化（不含化合物、项目号、同事姓名）。

## 5. 需要你确认的点
1. B1 的署名：流程是你"建立"还是"在已有流程上运行并扩展"？
2. B2/B4 里你是"分析负责人"还是"分析人员之一"？幻灯片里你是汇报人，工作清单里你是 TB 联系人。
3. 长读长（PacBio）你做过多少？
4. ~~招聘/面试~~：已确认（B6）。
