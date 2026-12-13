# Biogen（2022-01 → 2023-10）常用脚本与工作流程恢复（内部，不对外）

> 整理日期：2026-12-08。来源：GitHub `bioinfo-gao/Splicing_temp`（克隆时 HEAD = `b389d13`，2026-12-08；逐文件来源见 `original_recovered/SOURCES.tsv`）。
> 背景材料见 [Biogen_projects_inventory_cn.md](../../../company/My_working_history/Biogen_projects_inventory_cn.md)（项目、团队、结论数字），本文不重复。

## 0. 结论

- **有两条主线**：① bulk RNA-seq 表达分析（§1A，2026-12-12 补，此前整理遗漏）；② 剪接分析（§1）。
- **剪接主线恢复得比较完整**：小分子剪接调节剂（HTT / SMN2）RNA-seq 的**脱靶剪接评估**。
  链条是：DNAnexus 比对 → rMATS + LeafCutter + MAJIQ 三工具（HPC 批量提交）→ 合并成 master table → 每个对比按工具分别设阈值 → 收敛到基因层面（DSG）→ 化合物间重叠 / 与参照药比较 / 3 重复 vs 4 重复 → 与差异表达（DEG）联合解释 → sashimi 图 → 5′ 剪接位点 motif。
- `original_recovered/` 放**原样拷贝**的 57 个文件，加 1 份幻灯片方法文字摘录（6 份 pptx、35 页，§1 第 8–15 步的依据）；`reconstructed/` 放**整理后可直接复用**的 18 个文件（`00_config/` 两个配置文件、`07_motif_homer_5ss/` 两个脚本、其余 14 个脚本），参数取自原脚本或幻灯片，路径、化合物编号、项目号已通用化。
- **第二轮（2026-12-08 下午）补了 8 个下游脚本（08–15）**，对应 2023 年在主流程之后做的工作：on-target 外显子 dPSI 对 DSG 数、跨批次 DSG 一致性、下调 DEG 汇总表、5′ 剪接位点错配分析、MAJIQ LSV 类型解析、三工具 PSI 定义、剂量对 IC50 倍数、RASL-seq 候选排序。其中 08–10 有原始 R 代码可依；11–15 **没有代码留存，只能按幻灯片上的方法、公式和数字重写**，并用幻灯片上的数字做已知答案测试。
- 重建的 R 脚本 02–05、08–10 已用合成数据实际跑通；11–15 用幻灯片数字复算全部吻合（见 §4）。01、06、07 依赖 rMATS/LeafCutter/MAJIQ/ggsashimi/HOMER，本机没有装，**只做了语法检查和 01 的模拟提交（dry-run）**。
- **仍恢复不了的**：DNAnexus 上的比对应用本身（只有网页操作笔记）、PacBio 长读长部分、`supported_by_10x` 列的生成代码（只有使用它的代码，见 09 的说明）。

## 1A. Bulk RNA-seq 表达分析（DNAnexus → RNASequest → QuickOmics）

| 步 | 做什么 | 重建文件 | 依据 |
| :--- | :---: | :---: | :---: |
| 1 | FASTR/DNAnexus 上对整个 TST 项目跑比对与定量（GRCh38 v34 + ERCC，约 18 h），输出 RSEM count / TPM / effective length 和 RNA-SeQC 合并指标 | 无（网页操作） | `08_Docs_Notes/DNAnexus_procedures/` 笔记、运行日志里的文件路径 |
| 2 | `EAinit`：从 DNAnexus 输出目录建 ExpressionAnalysis 项目和 `config.yml` | `reconstructed/16_rnasequest_bulk_rnaseq.sh init` | 运行日志 |
| 3 | `EAqc`：PCA，检查协变量（Index_ID、RIN、板位等）与分组的关系，决定是否设 `covariates_adjust`（默认方法 limma） | `16_… qc` | 运行日志 |
| 4 | 填 `compareInfo.csv`（DESeq2，Shrink_logFC=Yes，LFC_cutoff 0.2），`EArun` | `00_config/compareInfo.csv`、`16_… run` | 运行日志、`12145.R` 内的笔记 |
| 5 | `EApub`：发布到 ShinyOne / QuickOmics 给项目组查看 | `16_… publish` | 运行日志 |
| 6 | 从 QuickOmics 对象取 DE 长表：padj < 0.05 且 \|log2FC\| > 0.585 → 每对比上下调计数、基因×对比矩阵、UpSet、目标基因（HTT/SMN 等）表 | `reconstructed/17_deg_summary.R` | `06_Code/R/quickOmics.R`、`01_Projects/TST12145/code/12145.R` |
| 7 | 下调 DEG 跨批次汇总；DEG × 剪接联合解释 | 脚本 10、05（§1） | — |

- **规模（原脚本注释里的记录）**：TST12188 的 GM 细胞 92 个样本、42 个对比，SH-SY5Y 68 个样本；TST11955 运行日志里有 iPSC/NGN2 各 22 个、共 44 个对 DMSO 的对比。
- **归属**：RNASequest 是 Biogen Research Data Sciences 组的流程（日志署名 Fergal Casey、Zhengyu Ouyang，公开仓库 `interactivereport/RNASequest`）。你做的是用它跑项目、定义对比和下游分析，**不要写成开发者**。
- **原始记录**：`original_recovered/10_bulk_rnaseq_notes/rnasequest_run_log_excerpt.txt`（原文件的节选，行号见文件首行）。
- **验证（2026-12-12）**：17 用合成数据跑通（2 个对比，上下调计数、阈值过滤、NA 处理与手算一致）；16 只做了 `bash -n`（本机没有 RNASequest），未实际运行。
- **没有整理的**：原仓库 `02_Analyses/DEG/` 是结果表和图，不是脚本，未拷贝。

### 1A-0. QuickOmics 之前：用 Miami 模板自己做 DEG（2022-02 起）

顺序：**先是自己的 R 脚本（本节），后改用组内 RNASequest（上表）**。

| 项目 | 内容 |
| :--- | :---: |
| 脚本来源 | Miami 时期的 `Differential_RNAseq` 模板（DESeq2）。仓库里留下的 `06_Code/R/plotting/PCA-plot-repel/*.rmd` 是带 Miami 数据路径的模板版本，**改成 Biogen 数据的那份脚本没有找到**（仓库全部历史提交、本机、邮箱附件都没有） |
| 改写版的文件名与位置 | `Differential_RNAseq_2022-04-13…`（Rmd，截图里页签把后半截断了），在 Biogen HPC `/camhpc/ngs/projects/TST11872/dnanexus/20220204181515_zhen.gao/code/`（目录按 RStudio 文件栏内容推断）。证据：`original_recovered/11_prequickomics_figures_2022/evidence_RStudio_tab_2022-05-30.png`。**只有文件名，没有内容**；2022-02/03 的图早于该日期，可能还有更早的版本 |
| 重建脚本（2026-12-12） | `reconstructed/18_prequickomics_deg.R`：读 RSEM `genes.expected_count.tsv`，按样本名分组 → PCA 3D（两种细胞）、PCA 2D（每种细胞）、全部化合物 vs DMSO 的 DESeq2 与 top 100 热图。三个画图函数从模板原样抽取。**是重建，不是原脚本** |
| 证据 | `original_recovered/11_prequickomics_figures_2022/`（9 个文件，2022-02-22 → 03-04，R 3.6.3 / 4.0.3）：iPSC、NGN2 的 PCA 2D/3D；`Top 100 most DE features (CompoundsvsiPSC_DMSO / CompoundsvsNGN2_DMSO)` 热图。标题与模板 `heatmap_2group` 一致 |
| 对应项目 | 第 1 批：推断为 TST11872（图上是 9 个化合物 + DMSO；同样的图在 2022-03-04 幻灯片 `HTT_OT_20220308_ZG.pptx`，标题页写明 3 月 4 日、114 样本；图本身不带项目号） |
| 单个化合物对 DMSO | 用 `../Miami_2016-2021/reconstructed/01_bulk_RNAseq/02_deseq2_two_group.R`（第 1 个参数给 RSEM 计数表） |
| 验证（2026-12-12） | 脚本 18 用按同一命名规则造的合成数据跑通（114 样本、38 组），三类图与 2022 原图版式一致；**没有真实计数数据，数值无法与原图核对** |
| 未确认 | 你记得做过"几个"项目；目前有文件证据的是两批（2022-03、2022-09），其余项目号待你补充 |

#### DEG 脚本修改历史（2026-12-12 据图和幻灯片反推）

| 时间 | 脚本 | 证据 |
| :--- | :---: | :---: |
| 2020-03 | Miami 模板 `Differential_RNASeq6-…-color-cluster.rmd` | 原件 |
| 2022-02-22 → 03-04 | 第 1 批改写版（文件名未知） | 图（`11_…`）+ 2022-03-04 幻灯片 |
| 2022-04-13 | **`Differential_RNAseq_2022-04-13…`**（改写后的文件名，后半截断） | RStudio 页签截图（2022-05-30） |
| 2022-09-12 | 第 2 批仍在用自己的作图代码 | 幻灯片 `HTT_OT_20220912_ZG_marked.pptx` 第 2–4 页 |
| 2023-03 | 幻灯片里出现 QuickOmics 界面（193 样本、三种细胞） | `HTT_OT_20230313_ZhenGao.pptx` 第 2 页 |

相对模板的修改：

| 修改 | 模板原样 | 改后（图上所见） |
| :--- | :---: | :---: |
| 分组 | 样本表的 `TYPE` | 细胞_化合物_高/低剂量（`_H`/`_L`）+ DMSO；第 2 批用 `3x`/`10x` |
| PCA 3D 形状 | 调用时只给一组 | 按细胞类型分（iPSC / NGN2） |
| PCA 3D 样本名 | 去掉了（`labels = integer()`） | 显示样本名 |
| PCA 3D 图例 / 尺寸 | 右侧；7×7 in | 底部三列；20×20 in |
| PCA 2D | 8×6 in | 每种细胞 12×8.5 in，点旁标 `化合物_重复_剂量`；另画一张两种细胞合并的 |
| 热图尺寸 | 5×9 in | 12.5×23 in（两个方向都是 2.5 倍） |
| 热图列标签 | 45° | 竖排 |
| 热图行名 | 注释后的 gene symbol | 带版本号的 Ensembl ID（即没有做注释合并） |
| 比较方式 | 实验组 vs 对照组 | 全部化合物合并 vs 该细胞的 DMSO |
| 第 2 批 2D PCA | `coord_fixed()` | 两轴比例不相等（去掉了固定比例）；先画全量，再剔除低质量样本重画 |

**图上看不出的**：低表达过滤阈值、DESeq2 公式、剔除了哪些低质量样本、第 2 批热图是否重做（2022-09-12 第 11 页沿用第 1 批的图）。以上修改已写进 `reconstructed/18_prequickomics_deg.R`（仍是重建版）。`11_…/PCA_2D.pdf` 在来源仓库里就是坏文件（内容全为 0），同一张图见 `12_slide_figures_2022/20220304_batch1_PCA2D_all114.png`。

## 1. 工作流程总图

| 步 | 做什么 | 重建脚本 | 原件（`original_recovered/Splicing_temp/`） | 证据级别 |
| :--- | :---: | :---: | :---: | :---: |
| 0 | 收到 TST 号 → 在 FASTR/DNAnexus 选全部样本、GRCh38 v34+ERCC 启动比对（约 18 h）→ `wget -i` 下载 BAM（链接 24 h 失效） | 只有笔记 | `08_Docs_Notes/DNAnexus_procedures/` | 原件 |
| 1 | 每个"处理 vs 对照"对比提交 rMATS、LeafCutter、MAJIQ 三个作业；可排除第 4 重复（rep4）重跑 3vs3 | `reconstructed/01_run_splicing_3tools.sh` + `00_config/` | `06_Code/pipelines_qsub/`（`2022-03-02-ZG_verified/` 三个包装脚本、`splicing/run.01–06`、`run.z*` 维护脚本） | 原件 |
| 2 | 三工具结果合并为 master table；按 `dPSI0.1_padj0.05_M50_EdPSI0.1_PdPSI0.9` 预过滤；新增过滤前后计数审计 | `reconstructed/02_make_master_table.R` | `06_Code/R/sub.make_master_table_v2.R`、`pipelines_qsub/splicing/sub.make_master_table_v2_ZG*.R` | 原件 |
| 3 | 按工具分别取阈值（rMATS 0.3、LeafCutter 0.25、MAJIQ 0.3）→ 每基因取最小 FDR（MAJIQ 取最大 P(dPSI)）与最大 \|dPSI\| → 基因×对比宽表与 0/1 矩阵 → DSG 计数柱图、UpSet、与参照药（risdiplam）的 \|dPSI\| 散点 | `reconstructed/03_dsg_gene_summary.R` | `06_Code/R/Down_stream_step6_plotting.R`、`plot_tools.R`、`01_Projects/TST12188/code/R_code_raw_12188.R` | 原件 |
| 4 | 3 重复 vs 4 重复：同一对比两种设计的 DSG 重叠（Jaccard） | `reconstructed/04_compare_replicate_designs.R` | `06_Code/R/4vs3_3vs3.R` | 原件 |
| 5 | DEG × DSG：每个对比把差异表达表与基因层面剪接表合并，分 DEG+DSG / 仅 DEG / 仅 DSG，标出"剪接改变 + 表达下降"（NMD 候选）；查 HTT/MSH3/FOXM1 | `reconstructed/05_deg_x_dsg.R` | `pipelines_qsub/splicing/tmp_DEG_DSG.R`、`06_Code/R/quickOmics.R` | 原件 |
| 6 | sashimi 图（HTT 毒性外显子区域，回答"为什么 HTT 没被检出为 DSG"） | `reconstructed/06_sashimi_plots.sh` | `06_Code/bash/install_and_run_ggsashimi_plot_short.sh` | 原件 |
| 7 | 5′ 剪接位点 motif：显著 SE 事件外显子 3′ 端 ±5 bp → 随机外显子做背景 → HOMER → 前 5 个 motif 与原始序列 | `reconstructed/07_motif_homer_5ss/` | `08_Docs_Notes/motif_analysis_notes.txt` | 原件（模板是同事写的，你重跑） |
| 8 | on-target 检查：每个对比取 HTT Ex49N 跳过型连接（chr4:3212709-3213958，hg38）的 LeafCutter dPSI（取最负的一条），与该对比的 DSG 数并排画三栏图；剂量标签统一成 5 位 nM | `reconstructed/08_on_target_eoi_vs_dsg.R` | `01_Projects/TST12188/code/R_code_raw_12188.R` 约 727–960 行 | 原件 |
| 9 | 跨批次 / 跨剂量一致性（批 1 = TST11872，2 = TST11955，3 = TST12086）：每批 × 细胞 × 剂量倍数的 \|dPSI\| 热图；同一化合物多批并排（NA 记 0、行和 > 0.1）；批间 DSG 重叠；3x 的 DSG 有多少在 10x 也出现 | `reconstructed/09_cross_batch_dsg_consistency.R` | `01_Projects/TST12086/code/12086.R` 约 44–330、1095–1170 行 | 原件（"3x supported by 10x"的定义是推断，见脚本注释） |
| 10 | 下调 DEG 汇总（padj < 0.05 且 log2FC < −0.585，即下调 1.5 倍；只取 3x 对比；剔除 2 个"下调基因上千"的异常对比）：按同事要求出两种版式（Magnus：各对比清单并排；Jessica：按基因合并），再出三批合并的全值表 | `reconstructed/10_reduced_deg_batch_tables.R` | `12086.R` 1174–1757 行 | 原件 |
| 11 | 5′ 剪接位点与 risdiplam/branaplam 共识 AnGA\|GTAAG 的错配数（n 不计）→ 分 0–1 / 2–3 / ≥4 三档 → 与 DMSO 下 PSI 的关系（错配多的基因 PSI_ref 多 > 0.8，dPSI 余地只有约 0.2）；标出 NGA\|GT 位点，并可与下调 DEG 取交集（Joon 的"带 NGA 毒性外显子的 DEG"问题） | `reconstructed/11_5ss_motif_mismatch.py` | 幻灯片（摘录见 `original_recovered/09_slide_method_excerpts/`） | 幻灯片（无代码留存；分档界限是我定的） |
| 12 | MAJIQ LSV 类型字符串（`s\|1e1.1o3\|…\|i`）拆成逐条连接，便于与 rMATS/LeafCutter 坐标对照 | `reconstructed/12_majiq_lsv_type_parser.py` | 幻灯片 `updated_understanding_of_MAJIQ*.pptx`、`20230428_HTT_pitfalls…pptx` | 幻灯片（Exons coords 与外显子编号的对应关系无法确认，脚本不做映射） |
| 13 | 同一组读段在三个工具下的 PSI：rMATS (C1+C3)/(C1+2C2+C3)，LeafCutter (C1+C3)/(C1+C2+C3)，MAJIQ C1/(C1+C2) 或 C3/(C2+C3)；说明为什么三个工具阈值不同、DSG 取并集 | `reconstructed/13_psi_definitions_three_tools.R` | 幻灯片 `20230621_SMN2_analysis_plan.pptx` | 幻灯片（2022 年 HTT 幻灯片把 LeafCutter 写成 C1/(C1+C2+C3)，与 2023 版不同；以能复算出例题的 2023 版为准） |
| 14 | 剂量设计：同一名义剂量在 iPSC 与 NGN2 中的实际 IC50 倍数不同（例：12 nM 在 iPSC 为 1.12 倍、NGN2 为 3.97 倍），比较按实际倍数分组 | `reconstructed/14_dose_fold_over_ic50.R` | 幻灯片 `HTT_OT_20221122_ZG.pptx` 第 3 页 | 幻灯片（分档界限是我定的） |
| 15 | RASL-seq 候选：参照药两个剂量的 \|dPSI\| 之和排序（NA 记 0），可并入 11 的错配数；sashimi 检查与毒理备注手填 | `reconstructed/15_rasl_candidate_ranking.R` | 幻灯片 `Bioinformatics_consideration-1005-2022.pptx` 第 8–13 页 | 幻灯片（排序规则由幻灯片 50 行表格反推，50/50 吻合） |
| — | 2023 年后期改用组内统一的 DNAnexus/Slurm 版本（`create_scripts.py` 生成每个对比的 run1–3.sh，`sbatch --dependency` 串联）；工具名变为 rmats_turbo / majiq_v2 | `03_dsg_gene_summary.R` 用 `--alg_rm rmats_turbo --alg_mj majiq_v2` 兼容 | `01_Projects/TST12188/code/main_ZG_GM_no_SMN1.sh`、`06_Code/python/submission.py` | 原件 |

## 2. 用法速查

```bash
R=/home/gao/Utilities/work_logs/Working_History/Biogen_2022-2023/reconstructed
# 1) 改 00_config/pipeline.env 与 comparisons.tsv 后提交三工具
bash $R/01_run_splicing_3tools.sh ./pipeline.env ./comparisons.tsv rmats,leafcutter,majiq
# 2) 每个对比合并（全部作业结束后）
Rscript $R/02_make_master_table.R --in_dir out/CMP_vs_DMSO --out_dir filt --out_prefix CMP_vs_DMSO
# 3) 多个对比汇总到基因层面
Rscript $R/03_dsg_gene_summary.R --in_dir filt --out_dir dsg --reference_regex REF_CMPD_10x
# 4) 3vs3 与 4vs4 比较
Rscript $R/04_compare_replicate_designs.R dsg4/binary_*.csv dsg3/binary_*.csv cmp_designs
# 5) DEG × DSG
Rscript $R/05_deg_x_dsg.R --deg deg_long.tsv --dsg dsg/summarytable_*.csv --map deg2dsg.tsv --genes HTT,MSH3,FOXM1 --out_dir dx
# 8) on-target 外显子 dPSI 对 DSG 数（02 的 master table + 03 的 binary 表）
Rscript $R/08_on_target_eoi_vs_dsg.R --master_dir filt --binary dsg/binary_*.csv --out_dir eoi --junction chr4:3212709-3213958
# 9) 跨批次一致性；design.tsv 列：batch summarytable comparison cell compound dose
Rscript $R/09_cross_batch_dsg_consistency.R --design design.tsv --out_dir xbatch --low 3x --high 10x
# 10) 下调 DEG 汇总；deg_design.tsv 列：batch comparison file
Rscript $R/10_reduced_deg_batch_tables.R --design deg_design.tsv --out_dir deg_tables --exclude cmpX_3x,cmpY_3x
# 11) 5'ss 错配（events.tsv 给 seq，或给 chr/strand/donor_last_exon_base 并加 --fasta）
python3 $R/11_5ss_motif_mismatch.py events.tsv out/prefix --fasta GRCh38.fa --down_deg down_genes.txt
# 12–14) 小工具，均带 --selftest
python3 $R/12_majiq_lsv_type_parser.py voila.tsv lsv_junctions.tsv
Rscript $R/13_psi_definitions_three_tools.R 16 20 29 54 0 79
Rscript $R/14_dose_fold_over_ic50.R dose_design.csv dose_fold.csv
# 15) RASL 候选
Rscript $R/15_rasl_candidate_ranking.R --summarytable dsg/summarytable_*.csv --rank_regex REF_CMPD_ --out rasl_top50.csv --motif out/prefix_5ss_mismatch.tsv
```

## 3. 归属与边界（写简历或对外讲时要注意）

| 文件 | 作者 | 依据 |
| :--- | :---: | :--- |
| `pipelines_qsub/splicing/sub.biogen_splicing_pipeline_mry_alltools_v3_DHmod.py`、`06_Code/python/pipeline.py` | 同事（文件名中的 mry、DHmod；脚本内引用其他同事目录） | 文件名与脚本内路径 |
| 三个 `*_ZG_model.sh` 包装、`run.01–06`、`sub.make_master_table_v2_ZG*.R`、下游 R 脚本 | 你（文件名带 ZG，或注释写 "ZG 2023-10-05"） | 文件名与注释 |
| `motif_analysis_notes.txt` 里的 python/HOMER 模板 | 同事写模板，你重跑并改了 bedtools 模块（`ZG_run.04...`） | 笔记内注释 "zhen :" |

**简历措辞仍按 inventory 文档 §5 的待确认项处理**（"运行并扩展" vs "建立"），本次恢复不改变这一判断。

## 4. 验证（2026-12-08 实测）

| 脚本 | 检查 | 结果 |
| :--- | :---: | :---: |
| 01 | `bash -n`；用空 BAM + 模拟 `sbatch` 跑 1 个对比、`EXCLUDE_PATTERN=rep4` | 3 个作业生成；rep4 被排除（每组 3 个 BAM）；LeafCutter groups 文件与 MAJIQ config 内容正确 |
| 02 | 合成 rMATS（5 类）/LeafCutter/MAJIQ（4 个 cutoff）结果，2 个对比 | master table 118 行（rMATS 60、LeafCutter 10、MAJIQ 48）；过滤审计表输出 |
| 03 | 上述 2 个对比 | 宽表、0/1 矩阵、计数柱图、UpSet、散点全部生成；**另写代码独立复算 13 个基因的最小 FDR，与脚本输出完全一致** |
| 04 | 4vs4 矩阵与人为删掉 3 个基因的 3vs3 矩阵 | 正确报出 only_4vs4 = 3，Jaccard 0.833 |
| 05 | 合成 DEG 长表 | DEG+DSG / 仅 DEG / 仅 DSG 计数、目标基因表、散点图生成 |
| 06、07 | `bash -n`、python AST 解析 | 语法通过；**未实际运行**（本机无 ggsashimi/HOMER） |
| 08 | 合成 4 个对比：目标连接写成两种格式、混入 rMATS 行、正 dPSI 行、相邻错误连接、一个对比没有目标行 | 只取 LeafCutter 负 dPSI 的目标连接（两种格式都识别），取最负值；0.04 uM 正确转成 00040nM；无目标行的对比保留为 NA；三栏 PDF 目视检查对齐 |
| 09 | 合成 2 批（批 1 带 nM 命名、批 2 带 3x/10x 命名）；另写代码独立复算 | 批间共有基因 6、"3x 在 10x 也出现" 8、合并后行和 > 0.1 的基因 39（剔除 1 个），三项与独立复算一致 |
| 10 | 合成 2 批 × 3 个对比，剔除 2 个"异常"对比；独立复算 | 单对比下调基因 12、合并后基因 51，与独立复算一致；合并表含未显著对比的值 |
| 11 | `--selftest`：幻灯片上 6 个靶点/脱靶位点序列；另用合成基因组测 +/− 两条链的取序列 | 错配数与人工逐位核对一致（SMN2 0、FOXM1 边界 1、SLC25A17 边界 4、HTT 1）；− 链序列正确反向互补为转录本方向 |
| 12 | `--selftest`：幻灯片 HTT 的 source 与 target 两个 LSV | 连接数、外显子数、位点编号解析正确 |
| 13 | `--selftest`：幻灯片 SMN2 外显子 7 例题 | 0.53 / 0.69 / 0.44 / 0.59 与 DMSO→RG7916 全为 1，全部复现 |
| 14 | `--selftest`：幻灯片 IC50 表 7 个剂量 × 2 种细胞 | 14 个倍数全部复现（1.12、3.97、…、4.39） |
| 15 | 幻灯片 50 行表格打乱顺序、随机加负号、0 改成 NA 后重新排序 | 排序结果与幻灯片顺序 50/50 一致 |

测试用的 R 环境：`/mnt/ex_8T_SSD/conda_envs/p53_rbio`（只读使用，未安装或修改任何包）。脚本不依赖 `optparse`，内置了参数解析。

## 5. 没有恢复 / 刻意没有拷贝的

| 内容 | 原因 |
| :--- | :--- |
| `05_Figures/plots/ZG/master_all.txt`（7.6 MB） | 结果数据，不是脚本 |
| `08_Docs_Notes/DNAnexus_procedures/download_method2/DNAnexus_export_urls-*.txt` | 下载链接清单（可能含临时签名），无流程价值 |
| `06_Code/system_utilities/conda_env.txt` | 含一个 Jupyter 访问令牌（应已失效，但不复制） |
| `06_Code/R/Suyun.R` | 杂项草稿（剪接），含 HPC 登录提示行。`random_txt_sh_and_R.r` 已于 2026-12-12 全文收入 `original_recovered/10_bulk_rnaseq_notes/`（令牌打码） |
| `NGSone_info_2023-06-26.txt`、`Pharmalex_*`、`drug_discovery_file_tree.txt`、`99_Archive/personal/` | 公司内部信息与个人文件，与流程无关 |
| `ggsashimi.py` | 第三方开源工具，按 06 脚本的说明从官方仓库安装即可 |
| PacBio 长读长、QuickOmics 展示平台 | 仓库里只有目录或结果，没有可复用的流程代码 |
| 幻灯片 pptx 原件（69 份） | 含大量内部化合物数据与图；只摘录了作为方法依据的 35 页文字（`original_recovered/09_slide_method_excerpts/`），其余可按 SOURCES 路径回原仓库查看 |
| `HTT_OT_20221108_ZG_for_RDS.pptx`（RDS 目录下那份）、`Bioinformatics_consideration-0928-2022.pptx` | 文件损坏，无法打开 |
| 160 样本 RNA-seq 稿件（`01_Projects/RNAseq_160_samples_manuscript/`） | 不属于 Biogen 工作：是 Miami 时期 Malek 实验室的 CEACAM1 / 人 Treg 稿件（参考文献全是 Treg/CEACAM1），只是放在了这个仓库；稿件里的生信方法段是占位符。记在 Miami README |

## 6. 保密提示

原件目录保留了化合物编号、TST 项目号和内部服务器路径（与你公开的 GitHub 仓库内容相同）；**重建脚本里全部改成通用名**。对外展示或放进作品集时只用 `reconstructed/`。
