# Miami 甲基化项目总结（内部，不对外）

> 写于 2026-12-06。回答："在 Miami 还讨论过 methylation，应该能查到 code，这个项目总结了么？"
> **答：之前只在 [Miami_2016-2021_work_history_cn.md](Miami_2016-2021_work_history_cn.md) §3.8 里占 3 行，没有单独总结。本文是首次单独整理。**
> 证据级别：**E1** = 邮件正文已读；**G** = 仓库文件名与我读过的脚本；**P** = 发表记录。
> **读了什么**：2 封邮件正文（2017-06-01，Lily Wang、Kandimalla 团队）；`DMR-comparison` 与 `getClusters` 两个仓库的文件列表；`DMR-comparison/code/` 里 3 个小文件（`ZG-note-to-run-com-p-time.txt`、`run_comb-p-with-time.sh`、`ZG_combp_time.R`）。
> **没读**：`lily_combp_Result.R`、`3_runCombp_myLW2LW2.R`、论文稿 docx、`SauravData/`、`SauraveCode/` 里的 R 脚本与 RDS/rda 数据、两封邮件里的附件。Gmail 里按 "methylation" 和 "DMR" 只检索到这 2 封相关正文，"Illumina 450K" 检索因 IMAP 错误未成功。

## 1. 总览

| 项目 | 时间 | 合作方 | 你的角色 | 产出 | 证据 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| A. 胃癌甲基化签名 | 2017-06 前后 | Goel / Kandimalla / Izumi（Baylor Scott & White）；Lily Wang 主分析 | 做了一轮初始分析（与 Lily 的结果不一致，见 §2）；之后抄送 | Izumi 等 Gastroenterology 摘要 2018 | E1；P |
| B. DMR 检测方法评估 | 2018-02 → 03（论文 2019 发表） | Saurav Mallik、Lily Wang | 用 comb-p 做运行、计时，补 Table 3 运行时间；整理仓库 | Mallik 等 Brief Bioinform 20(6):2224（2019） | G；P |
| C. coMethDMR | — | Lily Wang 组 | 作者之一 | Gomez 等 NAR 47(17):e98（2019） | P；**无代码证据** |
| D. RRBS 原始数据流程（Bismark）| 约 2019 年（你口述 "7 年前"）| Xue Xiao（肖雪） | **拿到她的流程纸片、与她讨论并在纸上做了批注**（你口述）；脚本在她的账号下；**你口述确认没有亲自跑过，只是学习了流程**，不计入工作经历 | 无发表 | 纸片照片（用户提供），见 §7.0 |

## 2. 项目 A：胃癌甲基化签名（Goel / Kandimalla / Izumi）

**时间线（2017-06-01，同一天内）**

| 时间 | 事件 | 来源 |
| :---: | :--- | :---: |
| 13:48 | Lily 写给你："我做了分析但结果不同，在我的分析里**没有任何 CpG 通过 FDR<0.05**，请你检查为什么我们结果不一样。" | E1 `17e2e6b5015ff977` |
| 14:56 | Lily 给客户发更新分析："样本量变了，因为我们发现之前**没有用正确的变量提取样本**，现在样本集更大。" | E1 `17e2e6a99d8b577d` |
| 17:21 | Kandimalla 团队回复：不习惯 M 值，要用**平均 β 值**算组间差；已知高风险 vs 低风险有 **17,754 个探针 p<0.05**；要求 ① 算 delta β（高危均值 − 低危均值） ② 保留 delta β>0.15 ③ 把第 2 步文件发给他们；之后由他们选探针，**你们可能要做 LASSO/SVM 建最终模型** | E1 `17e2e6a99d8b577d` |

**我能确认的**：你和 Lily 的初始结果不一致，随后样本集被修正（变量用错）；客户要求用 β 值与 delta β>0.15 过滤。
**我不能确认的**：
- "变量用错"是谁的分析、是否就是你们结果不一致的原因：邮件用的是 "we"，**我不下结论**。
- 之后有没有做 LASSO/SVM、最终探针列表是谁做的：**邮件里只有请求，没有结果**。
- 2018 年 Gastroenterology 摘要里你的署名位置：Scholar 列表里有这条，我没有核对作者顺序。

**代码**：没有找到这个项目的代码。Lily 邮件里提到的文件在她的 Dropbox 路径（`Zhen_Gao\Gastric\LWtest`），不在你的 GitHub/GitLab。GitLab 的 `MethyUtil` 是空项目（0 次提交）。

**可写进简历的说法**：参与一项胃癌 Illumina 甲基化芯片的复发风险签名分析（高/低风险组比较，delta-β 过滤，LASSO/SVM 建模由合作方继续）；已发表为 Gastroenterology 2018 摘要。**不要写成"主导"**——我没有证据。

## 3. 项目 B：DMR 检测方法评估（Mallik 等 Brief Bioinform 2019）

**论文**：Mallik 等，Brief Bioinform 20(6):2224（2019），Scholar 引用 137（见 [Miami 文档 §6](Miami_2016-2021_work_history_cn.md)）。

**代码位置**：GitHub `bioinfo-gao/DMR-comparison`（2018-03-13 创建）。

| 文件 / 目录 | 内容（我读过的部分标明） | 证据 |
| :--- | :--- | :---: |
| `PAPER - DMR comparison_2-26-2018 v2.docx` | 论文稿（**没读正文**） | G（仅文件名） |
| `Table 3-need time.docx` → `Table 3-time-ZG-updated.docx` | 原表缺"运行时间"，你补完后的版本。**"ZG-updated" 是你的文件名标记** | G（仅文件名） |
| `code/ZG-note-to-run-com-p-time.txt` | 你的运行说明：step1 `prepare_for_comb-P.R` → step2 `run_comb-p_with_time_for_each_miu.sh` → step3 `ZG_combp_time.R` | G（已读） |
| `code/run_comb-p-with-time.sh` | 对 50 组 Train/Test 数据各跑一遍 `comb-p pipeline -c 4 --seed 0.1 --dist 200 --region-filter-p 0.1 --annotate hg19`，用纳秒计时并累加毫秒数 | G（已读） |
| `code/ZG_combp_time.R` | 按 8 个模拟效应量 μ = 0、0.025、0.05、0.10、0.15、0.20、0.30、0.40 的重复实验目录，读 `run_time.txt` 求平均运行时间和标准差 | G（已读） |
| `code/lily_combp_Result.R`、`3_runCombp_myLW2LW2.R`、`process_data_for_comb-p.R` | 文件名显示 comb-p 的结果处理与运行（**没读**；`lily_` 前缀说明可能来自 Lily） | G（仅文件名） |
| `comb-p-18-03/`、`comb-p-real-data_3-9-2018/`、`summary of combp by me run by Zen 2.1.18/` | comb-p 的运行输出（真实数据 2018-03-09；"by me run by Zen" 是你的标注）；**没读内容** | G（仅目录名） |

**一个需要注意的小问题（代码卫生，不影响结论）**：`ZG_combp_time.R` 里 `time` 向量没有初始化、`get_time_sd` 的返回值写在最后一行赋值里，且有 "need access to this file" 之类的注释，说明这是**工作中的草稿，没有整理过**。若要作为作品展示，建议另写一份干净版本；**我没有改动原仓库**。

**你的角色（据已读证据）**：运行 comb-p、测量运行时间、补全论文 Table 3 的计时表。**论文的方法设计和统计框架没有证据显示是你做的**，不要写成主导。

## 4. 辅助仓库：`getClusters`（2018-03-12，Lily Wang 初始化）

- `SauraveCode/` 里有：`clusterLinePlot.R`、`combineDMRcpgs.R`、`corrHeatMap.R`、`pairwiseCorrPlot.R`，数据 `combined.dmrcate.cpgs.RDS`（约 11 MB）、`fullannotInd.rda`（约 76 MB）、`oneisland.csv`、`sampleInfo.csv`。
- 从文件名看是"合并 DMRcate 得到的 CpG → 聚类 → 画线图/相关性热图"的流程，**这是我根据文件名的推断，没有读脚本**。
- 提交记录：Lily 2017-12-31 初始化，你 2018-03-26 两次整理目录。README 只有 176 字节，说明是 DMR 聚类 R 包的早期雏形。**这与后来发表的 coMethDMR 的关系我没有证据，不推断。**

## 5. 方法学要点（可复述，均来自已读证据）

- 平台：Illumina 甲基化芯片（邮件里是探针级分析，17,754 个探针）。
- 统计：M 值 vs β 值；客户用 β 值均数差（delta β）解释生物学意义，阈值 0.15；差异检验用 FDR<0.05 作初筛（Lily 的初始结果）。
- 建模：LASSO、SVM（客户要求，是否执行未知）。
- DMR 方法：comb-p（距离 200 bp，seed p 0.1，region-filter p 0.1，hg19 注释）、Bumphunter、LASSO、DMRcate（后两者来自 `getClusters` README 与文件名）。

## 6. 还没做的事

| 事项 | 状态 |
| :--- | :---: |
| 读 `lily_combp_Result.R` 与 `3_runCombp_myLW2LW2.R`，弄清评价指标（灵敏度/特异性）是谁实现的 | 未做 |
| 读论文稿 docx，核对你被列为作者的位置与你写的段落 | 未做（docx 不能直接用 GitHub 工具读，需下载） |
| 回到 Gastroenterology 摘要核对作者顺序 | 未做 |
| 在 Miami 邮件里按更多关键词（如 "beta value"、"minfi"、"ChAMP"、"EPIC"）检索 | 未做 |
| 母版 `CV_master.json` 的 Brief Bioinform 条目：作者名 "Saurav Malek" 应为 **Saurav Mallik**，页码 "20:62224" 应为 **20(6):2224**（据 Scholar 记录和仓库里的 Saurav 命名） | **我没改**，母版是事实 SSOT，改之前需要你确认 |

## 7. 补充：与 Xue Xiao 讨论用 Bismark 做甲基化原始数据分析（2026-12-06 查证）

> **用户口述**（2026-12-06）：在 Miami 时与 Xue Xiao 讨论过用 Bismark（用户消息里拼作 "Bismarck"）做甲基化原始数据分析。
> **更新（2026-12-06 22:58 之后）**：你把 Xue Xiao 约 7 年前给你的两张纸拍照发到了 Gmail（主题 `Bismark Rrbs from Xue axial`，发件 zorin.gao@gmail.com，收件 biology.gao@gmail.com；邮件 uid `1a24ea756a40d5d6`，附件 `IMG_2461.jpeg`、`IMG_2462.jpeg`）。我已读取这两张照片，**纸片内容见 §7.0**。
> 她的 LinkedIn 主页（你提供，我**没有打开核对**）：https://www.linkedin.com/in/xue-xiao-2040302a/
> 在拿到照片之前的查证结果（保留，作为"邮箱里本来就没有记录"的证据）：**当时没有找到任何书面证据**；现在有了纸片这一份。


### 7.0 纸片内容（2026-12-06 读取；两张照片都是横向拍摄，已转正后转录）

**来源与证据级别**：用户口述"Xue Xiao（肖雪）约 7 年前给我的纸片"；照片本身没有日期、没有署名。**纸上的印刷文字是她提供的脚本/流程；纸上的手写批注（红笔和蓝笔）是你在和她讨论时写的**（你 2026-12-06 口述确认）。所以这两张纸同时证明：① 她把流程给了你；② 你们当面讨论过这份流程，你在纸上记了问题和备忘。照片**不能证明你用它处理过数据**。

**纸片 1（IMG_2461）：「ERRBS preprocessing workflow」流程图**

| 步骤 | 内容 |
| :--- | :--- |
| ① Fastq Trimming | base-quality > 20；`trim_galore -q 20 --stringency 5 --length 20 --rrbs -o ./trimdata $i` |
| ② Alignment | bismark（bowtie2，hg19）；参考基因组用 Ensembl 的 `Homo_sapiens.GRCh37.dna.primary_assembly.fa`，先 `bismark_genome_preparation --bowtie2 ./`，再 `bismark --bowtie2 -L 20 -N 0 --parallel 2 /nethome/xxx180/.local/lib/hg19_bismark $fl` |
| ③ Methylation level | 用 methylSig；上游 `bismark_methylation_extractor -s --bedGraph --cytosine_report --parallel 16 --genome_folder …/hg19_bismark $nm".sam"` |
| 手绘 | 一张基因组区域示意图，标注 "DMR"，旁边有 "TAD" 字样（**我看不清图的细节，不转录**） |

**纸片 2（IMG_2462）：5 步 shell 脚本（印刷）+ 批注（手写）**

| 步骤 | 印刷内容 | 我的转录把握 |
| :--- | :--- | :---: |
| Step1 Quality Control | `mkdir trimdata`；对每个 `*fastq.gz` 用 `nohup trim_galore -q 20 --stringency 5 --length 20 --rrbs -o ./trimdata $i &` 并行 | 高 |
| Step2 Bismark mapping with bowtie2 | 对每个 `S02*pre2_*trimmed.fq.gz`：`bismark --bowtie2 -L 20 -N 0 --parallel 2 …/hg19_bismark $fl`；注释：`-N for bowtie2, -n for bowtie1 as mismatch number of seed` | 高（样本名通配符 `S02*pre2_*` 的具体拼写**中等把握**） |
| Step3 Generate methylation results | 对每个 `*bt2.bam`：若没有 `.sam` 则 `samtools view -h` 转成 sam；然后 `bismark_methylation_extractor -s --bedGraph --cytosine_report --parallel 16 --genome_folder …/hg19_bismark $nm"sam"` | 高 |
| Step4 Calculate conversion rate | 注释："non-CpG conversion rate should be very close to 100%"；对每个 `*splitting_report.txt` 用 perl 一行式分别累加 CHG、CHH 环境下的 "Total methylated" / "Total C to T conversions"，用 `bc` 算比例，写入 `conversionRate.txt` | 中（perl 细节密集，我只确认了结构，**不保证逐字符正确**） |
| Step5 Generate input file for DMR calling for methylSig/methylKit | 对每个 `*bt2.CpG_report.txt` 用 perl 输出 `chrBase  chr  base  strand  coverage  freqC  freqT` 七列（`.fmt` 文件） | 中 |

**手写批注（你和她讨论时写的；转录把握低，只记能看清的）**
- 页首右侧蓝笔："fastQC for plotting"。
- 页右侧蓝笔：圈出 "methylSig.R"、"methylKit.R"，并写 "DMR"；还有一个我读不清的词（像 "genebos"/"gembos"，**不转录**）。
- Step4 旁红笔："Q1  why no space?  what's purpose?"（疑似问脚本里某处没有空格、用途是什么）。
- 右下蓝笔："- lane option; often write as -alone option"（**读不清，仅供参考**）。

**从纸片能确认的事实（以及只能这样写的限度）**

| 项目 | 纸片显示 | 限度 |
| :--- | :--- | :--- |
| 实验类型 | **RRBS**（流程图题为 ERRBS；`trim_galore --rrbs`）| 不是 WGBS；ERRBS 一般指 enhanced RRBS，**纸上没写全称** |
| 物种/基因组 | 人，hg19 / GRCh37（Ensembl primary assembly）| 与项目 A 的 Illumina 芯片（也是 hg19 注释）是不同数据类型 |
| 流程 | Trim Galore → Bismark（bowtie2）→ bismark_methylation_extractor → 转换率检查 → 整理成 methylSig/methylKit 输入 → DMR | 脚本里 `-s`（单端）、`S02*pre2_*` 说明有具体项目的样本命名，**纸上没写是哪个项目** |
| 运行环境 | 路径 `/nethome/xxx180/.local/lib/hg19_bismark`（她的账号下），`--parallel 16` | `/nethome/…` 与 Miami 的 Pegasus 集群路径风格一致，但**纸上没有写集群名**；`xxx180` 是账号式的目录名；**你口述确认这是她的账号**，所以脚本是在她的账号下运行的，不是你的 |
| 谁写的 | 印刷部分：Xue Xiao 提供（你口述）；批注：你本人（你口述） | 照片无署名，来源均为你的口述 |

**要写进简历的话，只能写成**："学习/使用过 Bismark + methylKit/methylSig 的 RRBS 分析流程（同事提供的流程）"，**前提是你确认自己确实用它跑过数据**。如果只是拿到流程并讨论过，不写进简历的"技能"，更不写"主导 RRBS 分析"。

### 7.1 查了什么、结果

| 检索对象 | 关键词 | 结果 |
| :--- | :--- | :---: |
| biology.gao@gmail.com（含 Miami 转发件） | `Bismark`、`Bismarck` | 唯一的 `Bismark` 命中是 **2015-02 UMass 集群账号通知**（软件模块列表里有 `bismark/0.9.0`），**不是讨论**，也不是 Miami；`Bismarck` 两条命中是无关的订阅邮件 |
| 同上 | `Xue`、`Xiao` | 命中的都是求职邮件（Columbia 的 Chenyi Xue、UW 的 Xiao-yu Liu）、LinkedIn 推荐、无关订阅；**没有任何一封是 Miami 同事 Xue Xiao**。`Xue Xiao` 作为整句检索时 IMAP 报错，所以我是分开查的 |
| 同上 | `bisulfite`、`WGBS`、`RRBS`、`methyl-seq` | `bisulfite` 只命中 Zymo 的广告邮件；`WGBS` 命中一封**空白主题的自发邮件**（2026-09-18，正文为空）；`RRBS` 命中的是 2021-09 的 GEO 提交邮件，**内容是 IBD Treg 的 RNA-seq，不是甲基化**；`methyl-seq` 无结果 |
| zorin.gao@gmail.com | `Bismark`、`Xue` | `Bismark` 命中 2026 年 Novogene 数据释放邮件（Athenomics，非 Miami）；`Xue` 无相关结果 |
| GitHub `bioinfo-gao` 代码搜索 | `bismark` | 只命中 `GZ_Projects_2026H1` 里 nf-core rnaseq 自带的 `igenomes.config`（含 BismarkIndex 路径），**不是你写的代码** |
| 旧账号 `bioinformatics-gao` 代码搜索 | `methylation`（此前已查） | 无结果；`bismark` 未单独再查 |
| 本机 `/home/gao/Utilities` 下的 md / txt / sh / R / py | `bismark`、`bismarck` | 无命中 |

### 7.2 可能的解释（都是推测，我无法区分）

- 讨论是**口头或在 Sylvester 内部通讯**（Teams、当面）进行的，没有转发到你的 Gmail。
- 你转发到 Gmail 的 Miami 邮件只有约 60 封，**我只读了其中一部分的正文，其余只读了主题**（见 Miami 文档 §8）；Gmail 的正文检索对已转发的那些邮件应当有效（`bisulfite` 能命中 Zymo 邮件的正文就是证据），所以**已转发的邮件里大概率没有**，但我没有逐封读完。
- 对方的名字拼写可能不同（如 Xiao Xue、Xue, Xiao、Xiaoxue）；我只试了 `Xue`、`Xiao` 两个词。

### 7.3 这个口述能写进什么

| 用途 | 建议 |
| :--- | :---: |
| 本文件 | 已按"用户口述，未找到记录"记入，**没有**写成已完成的工作 |
| 简历 | **你 2026-12-06 口述确认：没有亲自跑过，只是和 Xue Xiao 一起学习了这个流程。** 所以**不写成技能或经历**（不写 "Bismark/methylKit 分析经验"，更不写 "RRBS 分析"）。最多在面试里如实说"在 Miami 时向同事学习过 RRBS 的 Bismark 流程，没有独立运行过"。这条 **不进 CV_master.json**（无可写的成果） |
| 之前的 §2–§3 | 不改：那里的结论只来自邮件和仓库 |

### 7.4 要让这条补进去，需要你提供其中任一项

1. Xue Xiao 的完整姓名或 Miami 邮箱（用来精确检索）。
2. 讨论的大致时间和项目（哪个实验室的数据？WGBS 还是 RRBS？）。
3. 若有 Bismark 脚本或结果文件，给我路径。
