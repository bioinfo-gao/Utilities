# GitHub bioinfo-gao（当前账号）与 GitLab Zhen-Gao 盘点（内部，不对外）

> 整理日期：2026-12-06。**只读了仓库根目录列表和能直接读到的 README，没有克隆、没有读脚本逻辑。**
> 另一个旧账号 `bioinformatics-gao`（2015–2017，10 个仓库）见同目录 `GitHub_bioinformatics-gao_work_history_cn.md`。
> 证据级别：**G** = 仓库根目录/README；**M** = 仅仓库元数据（名称、描述、日期、语言）。

## 1. GitLab：Zhen-Gao（2026-12-06 用只读令牌 `read_api`/`read_repository` 读取）

> 账号 id 1743080，2017-11-01 注册；**共 4 个私有项目，0 个 group**。只读了项目元数据、文件列表、提交记录和 README，没读脚本逻辑。令牌存于 `~/.gitlab_readonly_token`（权限 600），**用完请到 GitLab 页面 Revoke**；对话里曾贴出过一个令牌，也请一并作废。
> 你说的"Miami 期间加入的集体项目离职后被移除"在这里得到印证：`members/all` 里能看到的项目只有这 4 个，被移出的项目不会出现。

| 项目 | 创建 / 最后活动 | 提交 | 内容 | 谁写的 | 对应工作 |
| :--- | :---: | :---: | :--- | :---: | :---: |
| `AtacSeq` | 2018-05-17 / 2018-06-26 | 91 次，2017-09-10 → 2018-04-13 | R 包 + bash 流程：安装 conda 环境（cutadapt、sambamba、samtools、picard、idr、pysam）、在 Pegasus 集群与本地运行 ATAC-seq（`atac_dnase_pipelines`，小鼠 mm10，样本如 IL2-at-16）、上传结果到 Dropbox、做 count 表、DESeq2 差异分析（`deseq2_wrappers`）、热图、ChIPseeker 注释、ChromHMM 注释、可及性与表达关联图；`inst/doc/todo.txt`；`DESCRIPTION` 仍是模板（作者栏未填） | **全部 91 次提交都是 Aimin Yan（用户名 aiminy）**；你是项目成员（Owner 50），另一成员 lilyAtGitlab（Lily Wang，Maintainer 30） | 对应 Malek 实验室的小鼠 ATAC-seq 时间序列项目。**仓库里 91 次提交都是 Aimin Yan（2017-09 → 2018-04），没有你的提交。你 2026-12-06 口述：Aimin 在 Miami 做了约一年半后离开，你接手做了约三年半，ATAC-seq 绝大部分工作是你做的，当时不会用 git，所以没有提交记录。**（口述，仓库本身不能证明；旁证见 Miami 文档 §3.1）流程的初版是 Aimin 写的，你是接手后的主要执行与维护者 |
| `getClusters` | 2018-03-26 | 3 次：Lily Wang 2017-12-31 初始化，你 2018-03-26 两次（"init"、"add to saparate folders"） | R 函数：`clusterLinePlot.R`、`combineDMRcpgs.R`、`corrHeatMap.R`、`pairwiseCorrPlot.R`；`SauravData/`、`data/` | Lily Wang（代码来源）；你整理目录 | 与 GitHub `getClusters` 同一份内容的 GitLab 镜像；DMR 方法评估（Mallik 等 2019） |
| `MethyUtil` | 2018-03-26 | 0（空项目） | 无 | — | 与甲基化工具相关的空项目，无信息 |
| `bio_backup` | 2023-10-25 | 1 次 "Initial commit" | 只有 GitLab 模板 README | — | 2023-10-25 与 GitHub `Splicing_temp` 同日建立，推测是 Biogen 离职时准备的备份仓库，**但里面没有内容** |

**结论**：GitLab 的提交记录里只有 `getClusters` 的 2 次整理提交是你的。`AtacSeq` 的提交全是 Aimin Yan 的，但据你口述，2018-04 之后的 ATAC-seq 工作主要由你接手完成（没有用 git 记录）；这部分工作的证据在邮件和 Nat Immunol 论文里，不在 GitLab。

## 2. GitHub bioinfo-gao：21 个仓库，按工作阶段归类

### 2.1 Miami 时期（2018–2019，G）

| 仓库 | 创建 | 内容 | 对应 Miami 工作 |
| :--- | :---: | :--- | :---: |
| `getClusters` | 2018-03-12 | README：DNA 甲基化区域聚类（DMR）R 包，三种模式 Bumphunter（相关性）、LASSO、comb-p；`SauravData/`、`SauraveCode/` | Mallik 等 Brief Bioinform 2019（DMR 方法评估）的代码与数据，见 Miami 文档 §3.8 |
| `DMR-comparison` | 2018-03-13 | 论文稿 `PAPER - DMR comparison_2-26-2018 v2.docx`、`Table 3-time-ZG-updated.docx`（你补了运行时间表）、`code/`、`comb-p-18-03/`、`comb-p-real-data_3-9-2018/`、`summary of combp by me run by Zen 2.1.18/` | 同上；"run by Zen"表明 comb-p 由你运行 |
| `Linux_and_Cluster_for_Omics` | 2018-03-13，**持续更新到 2026-03** | README 里有 Pegasus HPC 的 sshfs 挂载命令（`/projects2/med/bbc`）；目录：Lamp_Linux_tutorial、git_Advanced、git_LFS、WGS_WES、AI_Helper、AthenOmics_Backup、Value_Document、VS Code 配置等；含一个 20 MB 的 `myBigWig.bw` | 起点是 Miami 的 Pegasus 集群笔记，后来扩成通用 Linux/集群/AI 工具笔记；包含 Athenomics 备份目录 |
| `R-Bioconductor-Bioinfo-tips` | 2018-05-25 | README：git/GitHub、R、统计、生信学习笔记（bioMart、MEME、HOMER、GenomicRanges、GEOquery 等） | 学习笔记，无项目数据 |
| `R-bioinformatics-tools` | 2019-06-26 | README："记录 git 与 github 方法；解决各种问题的方法"；`setting.R`、`pythonEmbededInR*.py` | 工具/环境笔记（你自述当时还不太会用 GitHub） |

### 2.2 Biogen 时期（2022-01 至 2023-10，G）

| 仓库 | 创建 | 内容 |
| :--- | :---: | :--- |
| `Splicing_temp` | 2023-10-05 | 公开，说明 `my_working_code`，约 2284 个文件、1.7 GB；**已整理在同目录 `Biogen_projects_inventory_cn.md`**，此处不重复 |

### 2.3 离职后到 Athenomics 之前（2024–2025，M）

| 仓库 | 创建 | 语言 / 描述 | 性质（按名称与描述判断，未读内容） |
| :--- | :---: | :---: | :---: |
| `shiny_app`、`Shiny_Pro` | 2024-07-08 | Jupyter Notebook / — | R Shiny 学习或小应用 |
| `Classical_DS_ML` | 2025-01-23 | "A comprehensive machine learning repository containing 30+ notebooks on different concepts, algorithms and techniques." | 机器学习 notebook 集（描述可能转自公开课程仓库，**未核对是否为本人原创**） |
| `Sharing_ISL_python` | 2025-02-26 | Jupyter | 统计学习（ISL）Python 练习 |
| `Python_Omics_DS` | 2025-09-15 | "Python code for kinds of DS and Omics research" | Python 组学/数据科学代码 |
| `R_Omics_DS` | 2025-09-18 | "R code for kinds of DS and Omics research" | R 组学/数据科学代码 |
| `Python_Tools_Tested` | 2025-09-18 | Jupyter | 工具测试记录 |
| `LLM` | 2025-09-23 | Jupyter | LLM 学习笔记 |
| `R_Python_for_Same_Projects_ISLP` | 2025-10-30 | Jupyter | 用 R 与 Python 做同一批 ISLP 练习（与你"R→Python"转换一致） |

### 2.4 Athenomics 时期（2026-02 起，M）

| 仓库 | 创建 | 可见性 | 描述 |
| :--- | :---: | :---: | :--- |
| `GZ_Projects_2026H1` | 2026-02-24 | 公开 | 项目目录（HTML） |
| `GZ_Projects_2026H2` | 2026-02-03 | 公开 | "Projects_from_2026" |
| `GZ_Projects_2026M7` | 2026-07-21 | **私有** | "client projects, July 2026 onward"（客户项目，**不进简历、不引用**） |
| `GZ_Projects_2026Q4` | 2026-10-02 | 公开 | Python |
| `Utilities` | 2026-07-25 | 公开 | 工具/参考笔记整合库（即本机 `/home/gao/Utilities/`） |
| `claude-code-settings` | 2026-07-05 | **私有** | Claude Code 配置 |

> 提醒：Athenomics 的客户项目目录是否应当公开，不属于本次整理的范围，我没有评论；这些公开仓库里有没有客户信息，我没有检查。

## 3. 与简历的关系

- 这个账号里**唯一的"硬"Miami 证据**是 DMR 比较那两个仓库；其余是学习笔记。Miami 的核心证据在邮件，见 `Miami_2016-2021_work_history_cn.md`。
- 2024–2025 的仓库是自学/转型证据（Python、ML、LLM），适合在个人陈述里一句话带过，不适合当工作经历。
- 仓库描述（尤其 `Classical_DS_ML`）若来自他人资料，简历上不要写成自己的成果。
