# Biogen（2022-01 → 2023-10）常用脚本与工作流程恢复（内部，不对外）

> 整理日期：2026-12-08。来源：GitHub `bioinfo-gao/Splicing_temp`（克隆时 HEAD = `b389d13`，2026-12-08；逐文件来源见 `original_recovered/SOURCES.tsv`）。
> 背景材料见 [Biogen_projects_inventory_cn.md](../../../company/My_working_history/Biogen_projects_inventory_cn.md)（项目、团队、结论数字），本文不重复。

## 0. 结论

- **能恢复的核心流程只有一条，但恢复得比较完整**：小分子剪接调节剂（HTT / SMN2）RNA-seq 的**脱靶剪接评估**。
  链条是：DNAnexus 比对 → rMATS + LeafCutter + MAJIQ 三工具（HPC 批量提交）→ 合并成 master table → 每个对比按工具分别设阈值 → 收敛到基因层面（DSG）→ 化合物间重叠 / 与参照药比较 / 3 重复 vs 4 重复 → 与差异表达（DEG）联合解释 → sashimi 图 → 5′ 剪接位点 motif。
- `original_recovered/` 放**原样拷贝**的 57 个文件；`reconstructed/` 放**整理后可直接复用**的 9 个脚本，参数全部取自原脚本，路径、化合物编号、项目号已通用化。
- 重建的 R 脚本 02–05 已用合成数据实际跑通（见 §4）；01、06、07 依赖 rMATS/LeafCutter/MAJIQ/ggsashimi/HOMER，本机没有装，**只做了语法检查和 01 的模拟提交（dry-run）**。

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

测试用的 R 环境：`/mnt/ex_8T_SSD/conda_envs/p53_rbio`（只读使用，未安装或修改任何包）。脚本不依赖 `optparse`，内置了参数解析。

## 5. 没有恢复 / 刻意没有拷贝的

| 内容 | 原因 |
| :--- | :--- |
| `05_Figures/plots/ZG/master_all.txt`（7.6 MB） | 结果数据，不是脚本 |
| `08_Docs_Notes/DNAnexus_procedures/download_method2/DNAnexus_export_urls-*.txt` | 下载链接清单（可能含临时签名），无流程价值 |
| `06_Code/system_utilities/conda_env.txt` | 含一个 Jupyter 访问令牌（应已失效，但不复制） |
| `06_Code/R/Suyun.R`、`random_txt_sh_and_R.r` | 杂项草稿，含 HPC 登录提示行 |
| `NGSone_info_2023-06-26.txt`、`Pharmalex_*`、`drug_discovery_file_tree.txt`、`99_Archive/personal/` | 公司内部信息与个人文件，与流程无关 |
| `ggsashimi.py` | 第三方开源工具，按 06 脚本的说明从官方仓库安装即可 |
| PacBio 长读长、QuickOmics 展示平台 | 仓库里只有目录或结果，没有可复用的流程代码 |

## 6. 保密提示

原件目录保留了化合物编号、TST 项目号和内部服务器路径（与你公开的 GitHub 仓库内容相同）；**重建脚本里全部改成通用名**。对外展示或放进作品集时只用 `reconstructed/`。
