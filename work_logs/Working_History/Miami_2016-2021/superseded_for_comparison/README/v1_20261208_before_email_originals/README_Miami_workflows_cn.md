# University of Miami（2016-10 → 2021-12）常用脚本与工作流程恢复（内部，不对外）

> 整理日期：2026-12-08。背景（项目、合作实验室、发表、邮件证据编号）见
> [Miami_2016-2021_work_history_cn.md](../../../company/My_working_history/Miami_2016-2021_work_history_cn.md) 与
> [Miami_methylation_projects_summary_cn.md](../../../company/My_working_history/Miami_methylation_projects_summary_cn.md)，本文不重复。
> 逐文件来源（仓库、路径、提交号）见 `original_recovered/SOURCES.tsv`。

## 0. 结论

- **Miami 时期留下的原始代码很少**（你当时基本不用 git；服务器 `/data/ZG/` 与 Pegasus 上的代码都没带走）。能找回原件的只有 5 块：DESeq2 差异分析模板、MEME/FIMO motif 流程、DMR 方法比较中的 comb-p 计时、你本人写的 WES 流程文档、以及你接手的 ATAC-seq R 包（原作者 Aimin Yan）。
- 其余常用流程（ChIP-seq、ATAC-seq 下游、生存分析、WES 下游统计）**只能依据邮件里你写的 Methods 和参数重建**。这些脚本的工具、阈值、分组方式都来自邮件原文；**未写进邮件的具体命令行参数是按工具常规取的**，在每个脚本开头都标了"reconstruction"。
- 共 8 个工作流程，重建脚本 16 个；其中 5 个 R 脚本已用合成数据跑通（见 §4），其余只做了语法检查。

## 1. 工作流程总表

| # | 工作流程 | 代表项目（年份） | 重建脚本（`reconstructed/`） | 原件（`original_recovered/`） | 证据级别 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | bulk RNA-seq：STAR → featureCounts → CPM 过滤 → VST/PCA → DESeq2 两组比较（可加协变量）→ 火山图、热图 → GSEA（Wald 统计量排序）/ IPA | #130、#140、#189 Miyoung（EZH2）、#202 Picon-Ruiz、IL-33（2017–2020） | `01_bulk_RNAseq/01–03` | `01_RNAseq_DESeq2_template/Differential_RNAseq_ZG1.Rmd` | DESeq2 部分=原件；比对计数与 GSEA=邮件 Methods |
| 1b | 样本归属判定与重复样本识别（PCA + 层次聚类） | Abreu IBD 队列 #2（2020） | `01_bulk_RNAseq/04_assign_unknown_samples_and_duplicates.R` | 无 | 邮件（步骤与结果），无代码 |
| 2 | ChIP-seq：FastQC/MultiQC → BWA → MACS2（窄峰）/ SICER（H3K27me3 宽峰）→ DiffBind → 注释 → 与 RNA-seq DE 取交集、Venn、IPA | Briegel LBH（2020） | `02_ChIPseq/01–02` | 无 | 邮件 Methods（工具与版本） |
| 3 | ATAC-seq：ENCODE atac 流程 → Tn5 校正计数 → 样本相关矩阵 → DESeq2 差异可及性（padj<0.05、\|log2FC\|>0.58）→ ChIPseeker 注释（启动子=TSS 上游 1 kb）→ 与 RNA-seq 整合 | Moro/Malek Treg（2018–2021，Nat Immunol 2022） | `03_ATACseq/01–02` | `04_ATACseq_inherited_AtacSeq_pkg/`（91 次提交均为 Aimin Yan） | 包=原件（非你所写）；你的部分=邮件 + 你的口述 |
| 4 | WES 体细胞突变：FASTQ→uBAM → BWA/GATK 预处理 → 按正常样本来源分别建 PON → Mutect2 → FilterMutectCalls → ANNOVAR → PASS 非同义 → 突变负荷、拭子与组织一致性（Jaccard）、maftools oncoplot | 子宫内膜癌 WES（2019）、Tumoroid WES（2020） | `04_WES_somatic/01–03` | `05_WES_GATK4_Mutect2_ANNOVAR/Analysis_WES-matched-normal-2020-09-09.md`（软链接到你的原文档） | 流程=你的原文档；R 统计脚本=重建 |
| 5 | 生存分析：TCGA 四个终点（OS/DSS/DFI/PFI，来自 Pan-Cancer CDR）× 评分高低 25% 分组，KM + log-rank + Cox；非 TCGA 队列按基因表达分组 | TCGA-PAAD 基质（2020–21）；Schatz DLBCL TFRC/GAK（2019） | `05_survival/01–02` | 无 | 邮件（终点、分组、评审意见） |
| 6 | motif：峰顶 ±50 bp 或 5′UTR 取序列 → MEME（zoops）→ MEME-ChIP + HOCOMOCO v10 → FIMO → 含 motif 序列比例 | David Ho #130（2017–18）、Miyoung EZH2 | `06_motif_MEME_FIMO/01_meme_fimo.sh` | `02_Motif_MEME_FIMO/` | 原件（流程笔记 + Rmd） |
| 7 | DMR 方法比较中的 comb-p 运行与计时（8 个效应量 × 多次重复，补论文 Table 3） | Mallik 等 Brief Bioinform 2019 | `07_DMR_combp_timing/01_combp_runtime.sh` | `03_DMR_combp_timing/`（含 Lily/Saurav 的参考代码） | 原件 |
| 8 | 剪接（rMATS + DEXSeq → 5 类事件 → MEME） | Peng Zhang（2017） | `08_splicing_rMATS_DEXSeq_2017/README_cn.md`（只有步骤表） | 无 | 邮件，无代码 |
| — | Lily Wang 实验室给的参考代码（甲基化、RNA-seq PCA） | 2016 | — | `99_reference_code_from_colleagues/Lily_Wang/` | 原件（非你所写） |

## 2. 用法速查

```bash
R=/home/gao/Utilities/work_logs/Working_History/Miami_2016-2021/reconstructed
# RNA-seq
bash    $R/01_bulk_RNAseq/01_align_count_STAR_featureCounts.sh samples.tsv STAR_index genes.gtf out
Rscript $R/01_bulk_RNAseq/02_deseq2_two_group.R out/Count sample_info.csv de anno.csv shEZH2:shScram EPZ5687:DMSO
bash    $R/01_bulk_RNAseq/03_gsea_preranked.sh de/EPZ5687_vs_DMSO.rnk c2.cp.symbols.gmt gsea
# WES
bash    $R/04_WES_somatic/01_gatk4_mutect2_pon.sh samples.tsv ref.fasta exome.interval_list af-only-gnomad.vcf.gz
bash    $R/04_WES_somatic/02_annovar.sh /path/annovar /path/humandb wes/vcf
Rscript $R/04_WES_somatic/03_mutation_summary.R wes/vcf/annot_output sample_info.csv wes_summary
# 生存
Rscript $R/05_survival/01_tcga_survival_endpoints.R TCGA-CDR.csv stroma_score.csv surv quartile PAAD
```

## 3. 归属与边界

| 内容 | 作者 | 说明 |
| :--- | :---: | :--- |
| `Differential_RNAseq_ZG1.Rmd` | 你在 James Ban 模板上修改 | 文件头 "ZG modified from James with new annotation" |
| MEME/FIMO 流程笔记与 Rmd | 你 | 文件头 "Zhen Gao" |
| comb-p 计时脚本 | 你；`lily_combp_Result.R`、`3_runCombp_myLW2LW2.R` 可能来自 Lily | 文件名 |
| `getClusters`（DMR 聚类函数） | Lily Wang / Saurav Mallik；你只整理目录 | GitLab 提交记录 |
| `AtacSeq` R 包 | Aimin Yan（91 次提交） | 你 2018-04 起接手的部分没有 git 记录，证据在邮件与 Nat Immunol 作者位 |
| WES 流程文档 | 你（2019-10-22 起，2020-09-09 更新） | 文档署名 |
| BBSR 的 R 包装器（`run_bbsr_NGS_pip_*_ZG.r`）与 Cromwell WDL | Core 共用工具，你改了 `_ZG` 版本 | 文档描述；**原件未保存**，所以 01 脚本直接调用 GATK |

## 4. 验证（2026-12-08 实测）

| 脚本 | 检查 | 结果 |
| :--- | :---: | :---: |
| `01_bulk_RNAseq/02_deseq2_two_group.R` | 合成 featureCounts（8 个样本，2 组对比，各植入 100 个 4 倍上调基因） | EPZ vs DMSO：73 个 padj<0.05，其中 71 个是植入基因；PCA、火山图、热图、.rnk 均生成。**第一次测试得到 0 个差异基因，查明是我写的合成数据生成器有错（未植入差异），修正生成器后重跑；脚本本身未改** |
| `01_bulk_RNAseq/04_...R` | 同一数据，把 2 个样本的组织类型设为缺失 | 2 个样本都被归回正确组别 |
| `04_WES_somatic/03_mutation_summary.R` | 6 个病人 × 组织/拭子，合成 ANNOVAR 表 | 突变负荷、t 检验、Jaccard、maftools oncoplot 均输出；**用 Python 独立复算 P1、P5 的 Jaccard（0.2、0.2258），与 R 输出一致** |
| `05_survival/01_...R` | 180 个合成病人 + 5 个正常组织样本 | 正常样本（-11A）被排除；四个终点 HR、log-rank p、KM 图输出 |
| `05_survival/02_...R` | TFRC 植入生存效应、GAK 无效应 | TFRC 全体 p=4e-10；GAK 全体 p=0.27，符合预期 |
| `07_DMR_combp_timing/01_...sh` | 用模拟 `comb-p` 跑 6 个输入 | BED 排序、计时、按 μ 汇总均值/标准差正确 |
| 其余 `.sh` | `bash -n` | 语法通过，**未实际运行**（本机未装 GATK 全套、MACS2/SICER、ENCODE atac、HOMER/MEME 等，或需要真实数据） |
| `02_ChIPseq/02_*.R`、`03_ATACseq/02_*.R` | 未运行 | 测试环境缺 DiffBind / ChIPseeker / TxDb 包 |

测试 R 环境：`/mnt/ex_8T_SSD/conda_envs/p53_rbio`（只读使用，未安装或修改任何包）。

## 5. 恢复不了的（以及原因）

| 内容 | 原因 |
| :--- | :--- |
| 服务器 `/data/ZG/` 上的代码（`split_to_single_file_info.R`、`mutation_statistics1.R`、`calculate_mutation_burdon4.R`、`Schatz-code`） | 只在邮件和 WES 文档中被提到，文件本身没有留下 |
| BBSR 共用的 WES R 包装器与 WDL | 同上 |
| ChIP-seq 的实际命令（"chipseq pipeline ×2"、"ChIP-Seq data analysis_021020" 两封邮件） | 只读到主题行，正文与附件未读（见工作历史文档 §8 的 60 封未读清单） |
| 4 张 TCGA 生存图的脚本（"I used this script"） | 在邮件附件里，附件未读 |
| 甲基化芯片的实际分析代码（胃癌签名项目） | 文件在 Lily 的 Dropbox 路径下，不在你的仓库 |
| RRBS / Bismark | 你口述：只学习过，没有亲自跑过，所以不重建 |

**如果想恢复得更多**：读 §5 提到的那几封邮件的正文与附件（Gmail IMAP 可以取附件），其中 "chipseq pipeline"、"WES pipeline"、"survival analysis" 三封最可能带有原始脚本。是否值得花这个时间由你决定。
