# LatchBio 职位整理（2026-12-14）

## 最重要的三件事

1. **3 天期限已过，今天就该回信。** HackerRank 链接邮件和邀请信都在 12-11（周五）03:15 EST 到达（用户贴出邮件确认），72 小时在 12-14（周一）03:15 已满。邀请信写的是 "We ask that you submit within 3 days"（请求语气，且说项目到一份审一份），判断仍可补交，但要先打招呼。计时从点击开始，没准备好先不要点。
2. **这是第二次应聘同一家公司。** 11 月做的是 **AI Biologist – Cancer Biology**（11-05 项目记录为已提交），这次是 **AI Biologist – Genetic Medicines**，两个不同职位。
3. **猎头和官方两条线并行。** 猎头 Anna Rabello 12-10 要你回简历、由她上传；次日 LatchBio 直接给你发了测试。先不要让两边重复投递。

## 时间线

| 日期 | 事件 | 依据 |
| :--- | :---: | :---: |
| 2026-09-22 | 你从 yahoo 发给 biology 一封 "latchbio"：背景与数据类型的自我介绍（推断是投递用文字，邮件本身未说明用途） | 邮件 |
| 2026-11-01 | Saul Hernandez（Talent）邀请做 Cancer Biology (Applications) take-home | P48 `Email.txt` |
| 2026-11-05 | 完成两道题，论文为 Gilbert et al., NEJM 2014（RTOG 0825），附 LLM 实测与评分脚本 | P50 `README.md` 写 "Submitted 2026-11-05"；**未见 HackerRank 回执** |
| 2026-11-05 之后 | 对方是否回复：**查不到**（biology、zorin 邮箱无记录；yahoo 未查） | 邮箱检索 |
| 2026-12-10 09:46 | 猎头 Anna Rabello（qpexec）通话后来信，索要简历上传到对方 portal | 邮件 |
| 2026-12-11 03:15 | LatchBio Hiring Team 邀请做 Genetic Medicines take-home，抄送 talent@latch.bio、saul@latch.bio | 邮件 |
| 2026-12-14 | 你把上面两封转发到 biology.gao | 邮件 |

## 职位：AI Biologist – Genetic Medicines

原文存档：[LatchBio_GeneticMedicines_posting_raw_20261214.json](LatchBio_GeneticMedicines_posting_raw_20261214.json)
线上页面：<https://jobs.ashbyhq.com/LatchBio/f2f4defb-20e8-4d02-a30e-d7ab94b3ae22>（11-04 发布）。猎头说附了 JD，附件内容这次没读到，以下以官网版本为准。

| 项 | 内容 |
| :--- | :---: |
| 公司做什么 | 给 AI agent 出生物学 benchmark（benchmarks.bio），客户为 frontier labs 和 pharma |
| 岗位做什么 | 为基因治疗、基因编辑、RNA 治疗全管线设计评测任务与 case study，审查 agent 输出 |
| 地点 | Remote 或 San Francisco Mission Bay（onsite 优先） |
| 身份 | 支持 H-1B（新办和 transfer）、O-1、TN、STEM OPT |
| 薪酬 | OTE $140K–180K，**实发 = OTE × 每周 quota 完成率**，上不封顶 |
| 保底 | 美国境内为 W-2 全职，保底 base 按所在州规定；境外为 contractor |
| 福利 | 本人医保全额、家属 50%；401(k) 无 match；PTO 15 天起 |
| 流程 | take-home → pod lead 技术面 → C-suite 文化面 → offer → 背调 |

**面试时要问清楚：** quota 怎么定义、多数人的完成率、你所在州的 base 是多少。完成率低于 100% 时收入是否低于 OTE，原文公式是按比例计算。

## 匹配度（判断，不是原文）

| JD 要求 | 你的对应经历 | 判断 |
| :--- | :---: | :---: |
| PhD（生物医学相关） | Cancer Biology PhD | 符合 |
| 3 年以上 gene therapy / editing / RNA therapeutics 研发 hands-on | UMass Horae 基因治疗中心 AAV/CRISPR（2015-02 至 07）；Biogen 基因治疗剪接评估（2022–2023 的一部分）；Athenomics 基因编辑与载体整合 WGS 验证（2026-02 至今） | **主要缺口**：直接相关年限合计不足或仅勉强 3 年 |
| on-/off-target 数据解读 | Biogen splice modulator off-target（300+ RNA-seq 样本）；Athenomics 编辑验证 WGS | 强。注意 Biogen 那个项目是小分子，不能说成 RNA therapeutics |
| 药物设计、筛选、递送优化或 IND-enabling 设计经验 | UMass AAV/CRISPR 优化 | 偏弱 |
| 免疫原性、GLP toxicology、FDA/EMA 申报（后者为加分项） | 母版简历中没有 | 缺口 |
| AI agent 使用与判断 | Athenomics agent 工作流、decision table；11 月已做过同类出题 | 强 |

## 这次测试怎么准备

邀请信内容：最多 2 道题，从"你熟悉的公开数据集或论文"出发，要有唯一明确答案和只有专家能识破的陷阱；部分人还有第二部分（coding / quiz / 解题，不用 AI）；限时约 2–3 小时。

- **题材要换。** 上次的 GBM bevacizumab 不属于 genetic medicines。
- **形式可以复用。** 11 月那次的题面有 7 个必填部分、要求至少 2 次 LLM 实测并给确定性评分规则，见 [P48 题面转录](previous_cancer_assessment_P48/docs/P48_assessment_requirements_1105.md)。这次题面是否相同，打开前无法知道。
- **题材建议（判断）：** 从编辑的 on/off-target 判读出发，例如"caller 报告无缺失，但读段证据显示有"或"HEK293T 自带 SV40 造成载体整合假阳性"这类陷阱，改用公开数据构造。客户项目数据不能用。

## 给对方的草稿（只准备，未发送）

**A. 发给 talent@latch.bio（回复邀请信那一串）**

> Hi LatchBio Talent Team,
>
> Thank you for the invitation to the Genetic Medicines take-home. I would like to give it proper attention, and I am past the three-day window from your December 11 email. Could I submit it by [DATE]?
>
> Best,
> Zhen

**B. 回猎头 Anna**

> Hi Anna,
>
> Thank you for the call and the job description. Before you upload my resume: on December 11 I received a take-home invitation for the AI Biologist - Genetic Medicines position directly from LatchBio, and I had applied for their Cancer Biology position in November. Could you check with them how they would like to handle this, so that I am not submitted twice?
>
> Best,
> Zhen

## 相关材料

| 内容 | 位置 |
| :--- | :---: |
| 11 月 Cancer Biology 测试的工作项目 | [previous_cancer_assessment_P48](previous_cancer_assessment_P48)（链接到 `projects_2026Q4/48_Saul_LatchBio`） |
| 11 月提交包 | [previous_cancer_submission_P50](previous_cancer_submission_P50)（链接到 `projects_2026Q4/50_LatchBio_Submission`） |
| 可发给猎头的现有简历 | [../CV/Short_form/](../CV/Short_form/) 的 OmicsAI 版（偏组学与 AI agent）；尚无针对本职位的定制版 |
| 原始邮件（biology.gao） | [猎头](https://mail.google.com/mail/u/biologygao@gmail.com/#all/1a27797b6fbd1f98) · [LatchBio 邀请](https://mail.google.com/mail/u/biologygao@gmail.com/#all/1a277972cbd48c8f) · [09-22 自我介绍](https://mail.google.com/mail/u/biologygao@gmail.com/#all/1a0c979329fb29ee) |
