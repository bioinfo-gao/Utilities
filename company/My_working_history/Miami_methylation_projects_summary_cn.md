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
