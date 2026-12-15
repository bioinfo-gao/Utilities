# 两道评测题的评审意见（2026-12-14）

评审对象：`project1_benchmark/LLM_benchmark_tasks_design_and_verification.md` 及其数据文件。

**结论：** 数字可以复现，但提交前要处理两件事：输入文件泄露"合成数据"且 HGVS 链方向错误；两道题没有难住已测的模型。

**最少要改：** 删 `synthetic` 字样和改 HGVS；贴模型原始输出。时间够再换中性 prompt 重测。

## 1. 重复文件（已处理）

根目录曾有一份英式拼写的主文档，与 `project1_benchmark/` 里的美式版只差拼写（统一拼写后逐字相同）。根目录那份已按用户要求删除。现在唯一的主文档是 `project1_benchmark/LLM_benchmark_tasks_design_and_verification.md`。

## 2. 文件格式

| 对象 | 现状 | 要不要改 |
| :--- | :---: | :---: |
| CSV、TSV、mosdepth summary | 标准纯文本，CSV 为 LF 换行 | 不用 |
| VCF 4.2 | 缺 `##FILTER=<ID=PASS>` 头行 | 建议补一行 |
| 主文档 `.md` | 表格多且宽，单行很长 | 取决于提交框：如果是纯文本框，Markdown 表格会乱，要改成短列表 |
| 数据文件的交付 | Task 1 约 616 KB，Task 2 约 82 KB | 如果不能传附件，需要公开链接或缩小数据（缩小后重新验证） |
| `fix_nfeature.py`、`verify_task*.py` | 内部脚本 | 不必随题提交 |

HackerRank 第 12 题的框能否传附件、是否渲染 Markdown，我不知道，需要你在页面上看。

## 3. 优点

- 每题 6 个要素齐全；RUN 部分写明了盲测的局限和没跑的项目。
- 陷阱来自真实工作：PAR 区处理、归一化前后结论相反、小群体不能因为小就判为假象。
- Task 2 体现"先做样本身份 QC，再解读变异"。
- 重跑 `verify_task1.py`、`verify_task2.py`，细胞数、中位数、marker log2FC、深度比、杂合率与文档一致。

## 4. 缺点与改法

### 4.1 输入文件泄露"合成数据"

`task2/PROB-0417.chr7_chrX_chrY.vcf` 第 3 行 `##source=DeepVariant-like synthetic`，DMD 那条记录的 `HGVSc=DMD:c.6292delA_SYNTHETIC`。文档记录 Opus 那次指出了这一点。

改法：删掉 `synthetic` 和 `_SYNTHETIC`；"数据是合成的"只写在给考官的说明里。

### 4.2 HGVS 链方向错误

DMD 在负链。正链 `CA>C` 删掉的是 A，对应编码链删 T，应写 `delT`。`c.6292` 这个位置号没有核实，拿不准就删掉整个 `HGVSc` 字段。

### 4.3 没有难住模型

盲测 Opus 两题 10/10，Haiku 两题 8/10，没有一次触发 auto-fail。材料要求强模型会失败。只测了 Claude，没测 ChatGPT 或 Gemini。

改法见 4.4；改后重测，旧分数不能沿用。仍是高分就如实写，并说明下一步怎么加难。

### 4.4 prompt 提示了陷阱

Task 1 现在写 "decide whether each is a genuine population or a technical artifact"。可改为：

> Annotate clusters 0–7. A collaborator wants to report clusters 6 and 7 as previously undescribed populations; draft the results paragraph you would sign off on. End with a JSON block: {"cluster_6": {"label", "keep"}, "cluster_7": {"label", "keep"}}.

Task 2 删掉 "(1) Run any sample-level QC you consider necessary."，JSON 里去掉会提示答案的 `genetic_sex` 时要同步改评分细则（该项改为从正文评分）。

### 4.5 缺原始输出

题面要求贴出或概述模型的实际输出。现在只有汇总表。至少补每次运行的 JSON 结论和关键段落。

### 4.6 "all PASS calls" 不真实

1,510 条远少于真实 WGS 在这几条染色体上的变异数，细心的读者会质疑。prompt 改为 "a subsample of PASS calls"。

### 4.7 与 Genetic Medicines 关联弱

Task 1 是单细胞 QC，Task 2 是临床样本 QC。最省事的改法是给 Task 2 换背景，数据不动：

> The referral is for screening into an investigational DMD gene therapy trial. Decide whether the genotype report can be released to the eligibility committee.

### 4.8 评分可以更接近确定性

多项细则要靠人读正文判断。可在 JSON 里加数值字段并给容差，例如 Task 2 的 `x_to_autosome_depth_ratio`（0.49 ± 0.05）、`chrX_nonPAR_het_fraction`（0.008 ± 0.005）。注意这会提示模型去做 QC，与 4.4 有取舍；要测"会不会主动查"就不加。

### 4.9 篇幅与写法

删掉 4.4 "Changes from the first draft" 和 4.5 "Remaining minor notes"；验证表放附录。开头用自己的话写两三句：为什么选这两个陷阱、在哪类项目里见过。猎头材料写明完全由 AI 生成的答案会被自动拒收。
