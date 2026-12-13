# University of Miami（2016-10 → 2021-12）常用脚本与工作流程恢复（内部，不对外）

> 整理日期：2026-12-08（同日第三版：第二版补读了邮件附件和正文，第三版补了 8 个 2021–2022 年的方法文档）。旧版存档在 `superseded_for_comparison/README/`（v1、v2）。
> 背景（项目、合作实验室、发表、邮件证据编号）见
> [Miami_2016-2021_work_history_cn.md](../../../company/My_working_history/Miami_2016-2021_work_history_cn.md) 与
> [Miami_methylation_projects_summary_cn.md](../../../company/My_working_history/Miami_methylation_projects_summary_cn.md)，本文不重复。
> 逐文件来源（仓库/邮件编号、路径、提交号）见 `original_recovered/SOURCES.tsv`（68 行，含表头）。

## 0. 结论

- **邮件这个来源已经查尽。** 对 biologygao@gmail.com 全邮箱按附件类型（`.R/.r/.Rmd/.sh/.py/.pl/.ipynb/.zip/.gz/.tar/.html/.md`）检索，并在 238 封转发邮件正文里搜内联代码（10 封命中，有用的已收录）：2016-10 到 2021-12 期间的代码附件**只有 5 个**，全部在你 2022-01 离职前转发的那批邮件里，现已全部取回。其余命中都是 2012–2016 年求职附件或招聘通知，与 Miami 无关。
- 这次新找回 **34 个原件**（`original_recovered/10_email_forwards_2022-01/`），原件总数从 40 个增至 **74 个**。其中有 3 个是你本人写的代码：Schatz DLBCL 生存分析 `analysis6.R`、TCGA-PAAD 四终点生存 Rmd、HOMER 自定义 motif 库。另有 James Ban 的 4 个文件、11 份方法/报告文档（多数由你执笔；IPA 说明是 James 写的，1 份未注明作者）、16 封带方法细节的邮件。
- 用这些原件**改了 2 个旧脚本（另 1 个只加注释）、新增 9 个脚本**，`reconstructed/` 共 25 个文件（24 个脚本 + 1 份步骤表）。编号流程从 8 个增至 **9 个**（新增 #9 **TCGA 450K 甲基化**，2017 胃癌），另加 4 个子流程：ChIP-seq 下游（2b）、ChIP × RNA 整合（2c）、ATAC × RNA 整合与 LOLA（3b），以及生存分析里的间质签名（5 之 ③）。
- **第三轮（同日）**：又从同一批转发邮件取回 8 个方法文档（7 个 docx、1 个 pdf，见下表），`original_recovered/` 现**实测 81 个文件**（不含 SOURCES.tsv；第二版写的"74 个"按本次实测应为 73，差 1 个，原因未追查）。据此新增 2 个脚本：GREAT 输入与共同 GO 条目（`02_ChIPseq/05`）、IPA 疾病与功能按顶层类别汇总（`01_bulk_RNAseq/06`），`reconstructed/` 现为 27 个文件。

  | 新原件（`10_*/c_methods_and_reports/`） | 补到了哪一步 |
  | :--- | :---: |
  | `Figure legends and methods_ChIP_ seq_James_by_ZG.docx` | 流程 2 之 ③：p53 ChIP-seq（2022-12，离开 Miami 后帮 C. Gokulan 写）：BWA 0.7.17 → MACS2 2.1.1（对 mock）→ DiffBind 1.20 → ChIPQC 1.18.2 → goldmine 1.0 → ≥1.5 倍上调/下调峰送 GREAT，两样本 HyperFdrQ 都 < 0.05 的共同 GO BP（下调峰无富集） |
  | `Guy-ChipSeq-2021-12-28-2_James.docx`、`JB04_results_2020_01_06-raw.pdf` | 流程 2 之 ②：核心上游的逐条参数（cutadapt 1.15 `-nextseq-trim=20 -m 18 -a AGATCGGAAGAGC`；bwa `-l 32 -q 5 -k 2`；fastq-screen；MACS2 `-p 0.01 --nomodel --shift 0`；ENCODE 黑名单）。docx 注明由你根据 Daniel 的 JB04 报告第 2–6 页改写 |
  | `Juan-2021-08-23-2.docx` | 流程 1：配对样本用 GSEA preranked（Hallmark、C2_CP、C6）；IPA 取 \|log2FC\| > 0.585 且 q < 0.1 |
  | `Oandy_result-and-method-2021-10-25.docx` | 流程 1：计数由客户提供 → DESeq2 → IPA（FDR < 0.25；两组比较另加 \|log2FC\| > 0.585）→ Cytoscape EnrichmentMap（adj p < 0.25 且 p < 0.05）→ 疾病与功能按顶层类别计数、取 Max_adjp |
  | `Banerjee-result-report-2021-01-29.docx`、`Pilar-result-report-2021-01-08.docx` | 流程 1 的另一条路线：STAR → RSEM → FPKM → PCA → IPA（核心的标准交付格式） |
  | `ATACseq1.docx` | 流程 3：ENCODE ATAC 流程（mm10）；染色质状态用 Bogu 2015 脾脏 15 态合并为 10 态；goldmine 启动子 = TSS 上游 1 kb 到下游 500 bp；四类交叉；LOLA 以全部峰为背景、FDR < 0.05 的差异峰为输入 |

- **160 样本 CEACAM1 稿件**（放在 Biogen 仓库 `Splicing_temp/01_Projects/RNAseq_160_samples_manuscript/`，但属于 Miami 工作）：Malek 实验室，作者含你和 James Ban。人 Treg 与 CD4+ TEM，培养 4 h / 16 h，单用培养基、IL-2、anti-CD3/CD28 ± anti-IL-2；HiSeq SE100，每样本 25 M reads；DEG 阈值 FDR ≤ 0.01；ATAC-seq PE75，每样本 ≥ 40 M reads。**稿件里的生信方法段是占位符**（"(software, version)" 未填），所以没有可恢复的具体参数；RNA 部分按流程 1、ATAC 部分按流程 3 复用即可。
- **仍然找不到的**：服务器 `/data/ZG/`、`/data/apps/` 上的其他代码，以及 James Ban 的 GSEA 包装脚本（见 §5）。邮件只提到了文件名和路径，文件本身没有附在邮件里。

## 1. 工作流程总表

| # | 工作流程 | 代表项目（年份） | 重建脚本（`reconstructed/`） | 原件（`original_recovered/`） | 证据级别 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | bulk RNA-seq：FastQC → Trimmomatic 0.32 → STAR 2.5.0 → featureCounts 1.5.0 → CPM 过滤 → VST/PCA → DESeq2 → 火山图/热图 → GSEA（Wald 统计量排序）/ fgsea / IPA（疾病与功能按顶层类别汇总） | #130、#189 Miyoung、#202 Picon-Ruiz、Austin、Dunfa、Juan（2017–2021） | `01_bulk_RNAseq/01–06` | `01_*/Differential_RNAseq_ZG1.Rmd`；`10_*/c_*/`（Dunfa、Juan、Austin 报告方法段）；`10_*/b_*/Pipeline_rnaseq_III.html`（核心 SOP） | DESeq2=原件；版本号=报告原文；Trimmomatic 参数串与 STAR 参数=未保存 |
| 1b | 样本归属判定与重复样本识别 | Abreu IBD 队列（2020） | `01_bulk_RNAseq/04_*.R` | 无 | 邮件（步骤），无代码 |
| 2 | ChIP-seq 上游（三种做法）：① Briegel：BWA 0.7.17 → MACS2 / SICER 宽峰 → DiffBind 1.20 → goldmine；② Leclerc：核心 Daniel Karl 跑上游（cutadapt → bwa aln → samtools -F 1804 -q 30 → picard → MACS2 -p 0.01 → IDR）；③ p53（2022-12）：BWA → MACS2 对 mock → DiffBind → ChIPQC → goldmine → GREAT | Briegel LBH（2020）、Leclerc AMPK（2020–21）、Gokulan p53（2022） | `02_ChIPseq/01、01b、02、05` | `10_*/c_*/Guy-ChipSeq-2021-12-28-1.docx`（§4.1 逐条命令参数）；`10_*/d_*/2020-06-30_Briegel_*` | ①=邮件 Methods；②=报告原文参数 |
| 2b | **你做的 ChIP-seq 下游**：重叠峰合并成共同峰 → summarizeOverlaps 计数 → PCA → DESeq2（12 个比较）→ 注释 → HOMER 4.10（全部峰作背景） | Leclerc AMPK（2020-02/03） | `02_ChIPseq/03_consensus_peaks_deseq2_homer.R` | 同上报告 §5；`10_*/d_*/2020-02-1*`、`2020-03-13_*` | 报告原文 + 邮件 |
| 2c | **ChIP × RNA 整合**：DE 上/下 × H3K27ac 上/下 × H3K27me3 上/下 → 6 个 CSV + 9 个 Venn → RNA ∩（Ac 或 me3）送 IPA | Briegel LBH（2020-10） | `02_ChIPseq/04_chip_rnaseq_integration.R` | `10_*/d_*/2020-10_Briegel_*` | 邮件（文件名、列名、方向约定） |
| 3 | ATAC-seq：ENCODE 流程（bwa-mem, MACS 2.1.2, IDR）→ **同条件合并、跨条件"最长峰覆盖 >80% 则用最长峰"**（197,363 峰）→ 计数 → DESeq2 → 注释（goldmine：TSS 上游 1 kb 到下游 500 bp；染色质 10 态）→ HOMER | Moro/Malek Treg（2018–2021，Nat Immunol 2022） | `03_ATACseq/01–03` | `04_ATACseq_inherited_AtacSeq_pkg/`（Aimin Yan）；`10_*/c_*/02_Moro*EXPERIMENTAL_PROCEDURES*.docx`、`Summary_of_analysis_mouse*.docx` | 包=原件（非你写）；80% 规则=论文方法原文 |
| 3b | **ATAC × RNA 整合**：四类（更开放/更不开放 × 上调/下调；ATAC ≥1.5 倍且 P<0.05，RNA ≥2 倍且 FDR≤0.01）；两种处理 log2FC 的 Spearman 相关；LOLA（q<0.05） | Moro/Malek（2020–21） | `03_ATACseq/04、05` | 同上 + `10_*/d_*/2021-04-22_*`、`2021-0[59]_LOLA_*` | 论文方法原文 + 邮件 |
| 4 | WES 体细胞突变：GATK4 Mutect2 + PON → ANNOVAR → 突变负荷、Jaccard、maftools oncoplot | 子宫内膜癌 WES（2019）、Tumoroid WES（2020） | `04_WES_somatic/01–03` | `05_WES_*/Analysis_WES-matched-normal-2020-09-09.md`；`10_*/d_*/2021-09-16_maftools_*` | 流程=你的原文档；R 统计=重建 |
| 5 | 生存分析：① TCGA 四终点（CDR 表）× xCell StromaScore 四分位 1 vs 4；② Schatz DLBCL 基因表达中位数分组、Cox score test、按风险组分层；③ 间质亚型签名评分 + 前 50 基因热图 + Ward 聚类 k=3 | TCGA-PAAD（2020–21）、Schatz（2018–19）、Austin（2020-07） | `05_survival/01–03` | `10_*/a_code_by_ZG/`（**analysis6.R、Austin Rmd 均为你写的原件**）；`10_*/d_*/2020-07_Austin_*`、`2020-09-23_TCGA_*` | ①②=原件；③=邮件步骤 |
| 6 | motif：MEME/FIMO；HOMER 已知 motif 用自定义库（MotifDb Foxp3 → `write_homer`），去掉 Fox 家族冗余 motif 后重跑 | David Ho #130、Miyoung、Moro（2021-07） | `06_motif_MEME_FIMO/01_meme_fimo.sh` | `02_Motif_MEME_FIMO/`；`10_*/a_*/create_motifdb_Alejandro.R` | 原件 |
| 7 | DMR 方法比较中的 comb-p 计时 | Mallik 等 Brief Bioinform 2019 | `07_DMR_combp_timing/01_*.sh` | `03_DMR_combp_timing/` | 原件 |
| 8 | 剪接（rMATS + DEXSeq → MEME） | Peng Zhang（2017） | `08_*/README_cn.md`（只有步骤表） | 无 | 邮件，无代码 |
| 9 | **TCGA 450K 甲基化**：Xena 表型（II/III 期；2 年内复发=高危，随访≥2 年无复发=低危）→ 5 步探针过滤 → M 值 ~ 组 + 年龄 + 性别 → P<0.05 且 \|Estimate\|>1 | 胃癌复发签名（2017，你、Lily Wang、Xi Chen） | `09_methylation_450K_TCGA/01_*.R` | `10_*/c_*/Summary for Gastric Cancer dataset_5-31-2017.docx` | 分析摘要原文（逐步骤与每步数目）；代码=重建 |
| — | 同事给的代码（参考，不是你写的） | 2015–2021 | — | `99_reference_code_from_colleagues/Lily_Wang/`；`10_*/b_code_from_James_Ban/`（微阵列 limma→GSEA、SRA 上传〔已涂掉密钥路径〕、堆叠组成柱图、核心 GSEA/IPA SOP） | 原件 |

## 2. 用法速查（新增与改动部分）

```bash
R=/home/gao/Utilities/work_logs/Working_History/Miami_2016-2021/reconstructed
RS=Rscript
# RNA-seq（加了 Trimmomatic）与 fgsea
bash $R/01_bulk_RNAseq/01_align_count_STAR_featureCounts.sh samples.tsv STAR_index genes.gtf out
$RS  $R/01_bulk_RNAseq/05_fgsea_msigdbr.R de/X_vs_Y.csv fgsea "Mus musculus" "C2:CGP,C3:TFT:GTRD,C7"
$RS  $R/01_bulk_RNAseq/06_ipa_disease_function_categories.R ipa_diseases_bio_functions.txt ipa/X_vs_Y 0.25
# ChIP-seq：核心上游 → 你的下游 → 与 RNA 整合
bash $R/02_ChIPseq/01b_chipseq_upstream_core_flags.sh chip.tsv GRCh38_noalt_bwa hg38_blacklist.bed.gz chip
$RS  $R/02_ChIPseq/03_consensus_peaks_deseq2_homer.R samples.csv comparisons.csv diffpeaks genes_tss.bed
$RS  $R/02_ChIPseq/04_chip_rnaseq_integration.R rna_DE.csv h3k27ac.csv h3k27me3.csv integ MCF7
$RS  $R/02_ChIPseq/05_great_input_and_common_terms.R beds diffbind_report.csv great/ABS   # 上传 GREAT 网站，导出表格后：
$RS  $R/02_ChIPseq/05_great_input_and_common_terms.R common great_ABS.tsv great_HOBA.tsv great/common ABS HOBA
# ATAC-seq：峰集约简 → 与 RNA 整合 → LOLA
$RS  $R/03_ATACseq/03_reduce_peak_clusters_80pct.R peak_sheet.csv reduced
$RS  $R/03_ATACseq/04_atac_rnaseq_integration.R atac_DA.csv rna_DE_trt1.csv integ rna_DE_trt2.csv
$RS  $R/03_ATACseq/05_lola_region_enrichment.R sig_peaks.bed all_peaks.bed LOLACore/mm10 lola
# 生存与间质签名
$RS  $R/05_survival/02_gene_expression_survival_cohort.R count_dir clinical.tsv TFRC,GAK surv median UTF-16
$RS  $R/05_survival/03_stroma_signature_score_heatmap.R counts.csv gene_length.csv signature.csv stroma
# 450K 甲基化
$RS  $R/09_methylation_450K_TCGA/01_450k_probe_filter_and_linear_model.R beta.tsv pheno.csv probe_chr.csv exclude.txt meth
```

## 3. 归属与边界

| 内容 | 作者 | 依据 |
| :--- | :---: | :---: |
| `Differential_RNAseq_ZG1.Rmd` | 你在 James Ban 模板上修改 | 文件头 "ZG modified from James" |
| `Differential_RNASeq6-deleted-2-samples-3-with-color-cluster.rmd` | 你的 2020-03-14 版（Karoline Briegel 项目），是目前找到的最新 RNA-seq 模板；2021 年的版本没有找到（Miami 服务器与团队 Dropbox 已无法访问） | 文件头日期 "Mar 14, 2020"；取自 `Splicing_temp` 仓库 |
| `analysis6.R`（Schatz）、`Austin-21-quantile-*.rmd`、`create_motifdb_Alejandro.R` | 你 | 邮件由你发出，代码注释带 ZG |
| Leclerc 项目 ChIP-seq **上游**（cutadapt/bwa/MACS2/IDR） | **核心的 Daniel Karl**，不是你 | 报告 §4 标题 "Processing Pipeline by Daniel"；你 2021-07 给 PI 的邮件也说上游方法需由 Daniel 提供 |
| Leclerc 项目**下游**（共同峰、DESeq2、PCA、goldmine、HOMER） | 你 | 报告 §5 "Analysis Method by Zhen Gao" |
| Moro 论文 ATAC 的 80% 峰规则 | 论文方法写"we"；2018-08-03 会议记录里已出现这条规则（约 98% 的簇可被最长峰以 >80% 覆盖），记录没写由谁提出 | 会议记录 |
| LOLA 判读规则 | Lily Wang 定（q<0.05 后看 antibody/cellType/description） | 2021-05-06 邮件 |
| `Contrastheat_GSEA_James11_2015.R`、`data_submission_tnbc.R`、堆叠柱图函数、`Pipeline_rnaseq_III.html`、`IPA_description_2.docx` | James (Yuguang) Ban | 文件头或署名 |
| 胃癌 450K 分析摘要 | 你、Lily Wang、Xi Chen（署名顺序如此） | 文档署名 |
| `AtacSeq` R 包 | Aimin Yan | GitLab 提交记录 |

## 4. 验证（2026-12-08 实测，测试环境 `/mnt/ex_8T_SSD/conda_envs/p53_rbio`，只读使用）

| 脚本 | 检查 | 结果 |
| :--- | :---: | :---: |
| 全部 9 个 `.sh` | `bash -n` | 通过 |
| 全部 15 个 `.R` | `parse()` | 通过 |
| `01_bulk_RNAseq/01`（改） | 用只记录参数的假命令空跑 1 个 PE + 1 个 SE 样本 | PE 用 TruSeq3-PE、SE 自动换 TruSeq3-SE；featureCounts 只对 PE 加 `-p` |
| `01_bulk_RNAseq/05_fgsea`（新） | 17,517 基因的合成排序，在 1 个 C2:CGP 基因集（105 个基因）里植入信号 | 植入的基因集排第 1（padj 3e-47） |
| `02_ChIPseq/01b`（新） | 假命令空跑 2 个 HA 重复 + 1 个 input | input 不单独叫峰；两个重复进入 IDR；bwa/macs2 参数与报告一致 |
| `02_ChIPseq/03`（新） | 合成 BAM：5 个样本、200 个峰位点、30 个在 B 组植入 4 倍 | 1000 个抖动峰合并成 200 个共同峰；B vs A（2 对 2）检出 28 个，**其中 22 个是植入位点（召回 22/30），6 个假阳性**；**用 Python 另行读结果表复核** |
| 同上，无重复比较 | C vs A（1 对 2，未植入任何信号） | 按"倍数 ≥2"规则标出 39 个峰，**全部是偶然波动**。说明无重复的 ChIP 比较只给倍数、不能当显著性用 |
| `02_ChIPseq/04`（新） | 6 个基因手工构造、答案已知 | 6 个文件的基因数与手算一致（例如 G1：RNA 上调、Ac 上调、me3 下调） |
| `03_ATACseq/03`（新） | 手工构造 3 种簇（最长峰覆盖 100% / 60% / 单峰）+ 重复合并 | 输出 4 个峰，与手算一致 |
| `03_ATACseq/04`（新） | 3,000 基因的合成数据 | 一致方向 460 对、不一致方向 5 对；Spearman ρ=0.878（按构造的理论值约 0.89） |
| `03_ATACseq/05_lola` | 只做语法检查 | **未运行**（测试环境没有 LOLA 包，也没有 LOLACore 数据库） |
| `05_survival/02`（改） | 150 名合成病人，TFRC 有效应、GAK 无效应，featureCounts 格式计数文件 | 8 张图（2 基因 × 全体 + 3 个风险组），与原件数目一致；**另用 `survdiff` 独立计算 TFRC p=9.39e-11、GAK p=0.531，与脚本完全一致**。第一次测试报错：从文件名 `DLBCL_1001.count` 取 ID 时没先去掉扩展名；按原件的做法改成先截掉第一个 "." 后面的部分 |
| `05_survival/03`（新） | 45 个样本，分 3 组（间质激活型高 / 正常型高 / 混合） | 3 个簇与 3 组一一对应（15/15/15）；签名比例 0.90/0.11/0.54；能报出 2 个未匹配基因 |
| `09_methylation/01`（新） | 3,000 个探针、60 个样本，每步过滤都植入了答案 | 每步剔除的数目与构造相符（非变异探针 69 个 = 植入 40 + 随机产生 29，**用 Python 独立核对过**）；植入的 100 个 CpG 有 99 个被选出，无假阳性；**3 个探针（含有缺失值的）与逐个 `lm()` 的估计值和 p 值完全相同** |
| `01_bulk_RNAseq/06`（新，第三轮） | 合成 IPA 导出（含标题行、一条注释跨 2 个类别、一条 B-H p > 0.25） | 按 0.25 截断后 Cancer 3 条、Max_adjp 0.20，另两类各 1 条，与手算一致 |
| `02_ChIPseq/05`（新，第三轮） | 合成 DiffBind 报告（log2 Fold 0.6 / 0.5 / −0.585 / −1.2）；两份合成 GREAT 导出 | 上调 1、下调 2（0.5 未入选）；BED 起点正确减 1；两样本都 < 0.05 的条目只有 1 个，与构造相符。**GREAT 网站那一步本身不能本地测试** |

## 5. 仍然恢复不了的

| 内容 | 现状 |
| :--- | :---: |
| 核心 ChIP-seq 流程 `/data/apps/chipseq/run_bbsr_NGS_pip_chipseq_ver.1.2.r` 与 `Peng_chipseq_hmarker_0109.Rmd`（James Ban，2019-10） | 邮件只写了路径，没有附件 |
| James 的 `GSEA_batch.R`、`GSEA_summary.R`、`text2excel.R`、`Pathway_RNAseq.Rmd` | SOP 只描述了参数，文件在当年核心的 H: 盘上 |
| `/data/ZG/` 上 Schatz 以外的代码（`split_to_single_file_info.R`、`mutation_statistics1.R`、`calculate_mutation_burdon4.R`） | 同上 |
| BBSR 的 WES R 包装器与 WDL | 同上 |
| Trimmomatic 参数串、STAR 参数、Briegel ChIP 的 MACS2/SICER 参数、无重复 ChIP 比较当年用的倍数阈值 | 报告里只写到工具和版本 |
| 间质签名的基因权重表（Austin 那篇参考文献随附的） | 邮件没有点名是哪篇论文；脚本要你自己提供 `gene,factor,weight` |
| 胃癌 450K 的实际 R 代码 | 只找回了分析摘要（步骤与每步数目齐全），代码在 Lily 的 Dropbox 里 |
| 你本地当年的 `~/Dropbox/BBSR_P/` 项目目录 | 邮件里提到过这个路径，但本机 Dropbox 与已连接的 Dropbox 账号里都检索不到 `BBSR_P` |
| RRBS / Bismark | 你口述：只学过、没亲自跑过，所以不重建 |

**还能再找的地方**（需要你决定，邮件来源已经查尽）：你当年个人 Dropbox 账号里的 `BBSR_P/`（若该账号还在）；Miami Box 共享文件夹（邮件里有十几个 `miami.app.box.com` 链接，离职后大概率已无权限）。
