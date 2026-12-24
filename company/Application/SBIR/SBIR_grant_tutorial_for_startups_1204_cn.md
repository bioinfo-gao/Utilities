# 创业公司 SBIR / STTR Grant 申请教程

> 写作日期：2026-12-04　｜　预计阅读：约 60 分钟
> 读者：生物技术/生信创业公司的科学家与创始人，第一次准备 SBIR 申请
> 术语约定：英文为主，首次出现给中文译名。重点放在 **NIH SBIR**（生物医学公司最主要的来源），其他机构单列一节。
> **时效性声明（务必先读）**：
> - 金额上限、截止日期、表格版本每年都会变，**以当期 NOFO（Notice of Funding Opportunity，资助机会公告）原文为准**。
> - **SBIR/STTR 的国会授权在 2025-09-30 到期**（与当时的联邦政府停摆同期），其间新拨款暂停。
>   作者知识截止（2026 年中）时无法确认最终的再授权条款 ⇒ **动手准备前先在 sbir.gov 和 NIH SEED 网站核实项目当前状态**。
> - 文中标 **[待核实]** 的是作者不确定或近期可能变化的点。

---

## 0. 一页结论

1. **SBIR 是"非稀释性资金"（non-dilutive funding）**：不占股份、不用偿还，**知识产权（IP）归公司**。
   对早期生物科技公司，它常是种子轮之前或与种子轮并行的第一笔钱。
2. **它资助的是 R&D 的技术风险，不资助日常业务**。"测序 + 分析服务"本身不能申请；
   **要申请的是一个有创新性、可商业化的新产品或新技术**（新软件工具、新检测方法、新算法），并说明它解决什么健康问题。
3. **三阶段**：Phase I（可行性，约 30 万美元，6–12 个月）→ Phase II（全面开发，约 200 万美元，2 年）→ Phase III（商业化，不用 SBIR 的钱）。
4. **资格硬门槛**：营利性美国小企业，≤ 500 人，> 50% 由美国公民/永久居民（或符合条件的实体）拥有和控制；
   **SBIR 的 PI 必须 > 50% 时间受雇于该公司**。
5. **注册要提前 6–8 周开始**：SAM.gov（UEI 编码）、SBA Company Registry、Grants.gov、eRA Commons。**这是首次申请者最常见的失败原因**。
6. **NIH 一年 3 个标准截止日**：**1 月 5 日、4 月 5 日、9 月 5 日**。从提交到拿钱通常 **7–10 个月**。
7. **成功关键**：一页 **Specific Aims（具体目标）**、**可量化的 Phase I 里程碑（milestones）**、
   早期与 **Program Officer（PO，项目官员）** 沟通、可信的商业化路径。
8. **2025 年 NIH 新规，与我们直接相关**：NIH 声明**主要由 AI 生成的申请书不被视为申请人的原创**，可能被拒绝或追究
   （NOT-OD-25-132），并限制每位 PI 每年的申请数。**AI 只能做辅助，不能代写**——见 §9。

---

## 1. SBIR / STTR 是什么

### 1.1 法律与资金来源

- **SBIR（Small Business Innovation Research，小企业创新研究计划）**：1982 年立法设立。
- **STTR（Small Business Technology Transfer，小企业技术转移计划）**：1992 年设立，要求小企业与**研究机构（大学、非营利研究所）**正式合作。
- **资金机制**：外部研发（extramural R&D）预算超过 1 亿美元的联邦机构，必须拿出固定比例给 SBIR（**3.2%**）；
  超过 10 亿美元的机构另拿 **0.45%** 给 STTR。
- **参与机构**：SBIR 有 11 个（NIH/HHS、DoD、DOE、NSF、NASA、USDA、DHS、DOT、DOEd、EPA、NIST/DOC），
  STTR 有 5 个（DoD、DOE、HHS、NASA、NSF）。**NIH 是生物医学领域最大的资助方**，每年 SBIR + STTR 超过 10 亿美元。
- **主管协调机构**：**SBA（Small Business Administration，美国小企业管理局）** 制定统一政策，各机构自行执行。

### 1.2 SBIR vs STTR

| 项目 | SBIR | STTR |
| :--- | :---: | :---: |
| 合作方 | 可选（可外包，但比例受限） | **必须**有美国研究机构（RI，research institution）合作 |
| 工作量比例（Phase I） | 小企业 **≥ 2/3** | 小企业 **≥ 40%**，研究机构 **≥ 30%** |
| 工作量比例（Phase II） | 小企业 **≥ 1/2** | 同上 |
| PI 受雇要求 | **PI 主要受雇于小企业（> 50%）**，授予时与执行期间都要满足 | PI 可以是研究机构的人 |
| 额外文件 | — | **IP 分配协议（allocation of rights agreement）** |
| 适合场景 | 技术已在公司内，团队全职 | 技术来自大学实验室，创始人仍在学术界 |

> **选择原则**：创始人还在大学任职、技术许可（license）自大学 ⇒ STTR；团队已全职在公司 ⇒ SBIR。
> NIH 的多数 SBIR 主题也同时开放 STTR，可以按 PI 情况选。

### 1.3 三个阶段

| 阶段 | 目的 | NIH 一般金额（指导值） | 期限 | 备注 |
| :--- | :---: | :---: | :---: | :---: |
| **Phase I** | 技术**可行性（feasibility）**与概念验证 | SBA 指导上限约 **$314K**（2024 年调整值）**[待核实当年值]** | SBIR 约 6 个月–1 年；STTR 约 1 年 | 部分主题有 waiver（豁免）可超过上限 |
| **Phase II** | 完整研发，走向产品原型/验证 | 约 **$2.1M**（同上）**[待核实]** | 通常 2 年 | 一般需完成 Phase I；**Direct to Phase II** 允许跳过 |
| **Phase IIB** | 需要监管审批的产品（如药物、器械）的后续研发 | 依 IC 而定，可达数百万美元 | 最多 3 年 | 部分 IC（Institute/Center，NIH 下属研究所/中心）提供 |
| **Phase III** | 商业化 | **不是 SBIR 资金**；来自私人投资、销售、其他政府合同 | — | 享有政府采购中的优先/sole-source（单一来源）地位 |

**特殊机制**：

| 机制 | 含义 | 适用情况 |
| :--- | :---: | :---: |
| **Fast-Track（快速通道）** | Phase I + Phase II 一次提交、一次评审 | 可行性数据较充分，里程碑清晰 |
| **Direct to Phase II（直接进入 Phase II）** | 跳过 Phase I | 已用其他资金证明可行性 |
| **CRP（Commercialization Readiness Pilot，商业化准备试点）** | Phase II 后的商业化相关活动（监管、制造等） | 已有 Phase II 的公司 |
| **I-Corps at NIH** | 客户发现（customer discovery）训练 | 有 Phase I 的团队申请补充资助 |
| **TABA（Technical and Business Assistance，技术与商业辅助）** | 额外经费请第三方做市场、监管、IP 等辅助 | Phase I 最多约 $6,500，Phase II 最多约 $50,000 **[待核实]** |

---

## 2. 资格（Eligibility）——逐条核对

| 条件 | 要求 | 常见坑 |
| :--- | :---: | :---: |
| 组织形式 | **营利性**（for-profit）企业，主要营业地在美国 | 非营利、学术机构不行 |
| 规模 | 含关联公司（affiliates）**≤ 500 名员工** | 关联方计算：大股东控制的其他公司员工也算 |
| 所有权 | **> 50%** 由美国公民或永久居民（个人）拥有且控制；或其他符合条件的小企业；或（NIH 等已选择参与的机构）多家 VC/对冲基金/私募基金合计控股 | 外国股东过多直接不合格；VC 控股需机构允许 |
| PI（SBIR） | 授予时及项目期间 **> 50% 受雇于申请公司** | 大学全职教授当 SBIR PI 不行（考虑 STTR 或 MPI） |
| 研发地点 | 工作须在美国境内完成 | 外包海外须特批，极少获准 |
| 商业化基准（benchmark） | 过去多年拿过大量 Phase I/II 的公司须达到 **Phase I→II 转化率** 和 **商业化基准** | 新公司一般不受影响 |
| 外国风险（foreign risk） | **2022 年《SBIR and STTR Extension Act》**要求披露与"受关注国家"（foreign countries of concern）的关系，机构做尽职调查（due diligence） | 有相关合作/投资/雇佣关系必须如实披露；**隐瞒的后果远比披露严重** |

> **公司内部自查（建议）**：在决定申请前，用一张表列出：股权结构表（cap table）、所有关联公司、PI 的雇佣比例与其他兼职、
> 所有外国资金来源/合作/人员任职。这一步应由创始人与公司法务/会计确认，**不是科学团队自己判断**。

---

## 3. 注册（Registrations）——首次申请必须提前 6–8 周

| 顺序 | 系统 | 得到什么 | 耗时 | 备注 |
| :--- | :---: | :---: | :---: | :---: |
| 1 | **login.gov** | 联邦系统统一登录 | 当天 | 多个系统共用 |
| 2 | **SAM.gov**（System for Award Management） | **UEI（Unique Entity Identifier，唯一实体标识符）**、CAGE code | **1–4 周甚至更久**（实体核验 entity validation 常卡住） | **每年必须续期**；公司名称和地址必须与法律文件完全一致 |
| 3 | **SBA Company Registry**（sbir.gov） | **SBC Control ID** 和注册 PDF | 当天 | PDF 要附在申请里 |
| 4 | **Grants.gov** | 组织账户、AOR（Authorized Organization Representative，授权组织代表）角色 | 1–2 周 | 依赖 SAM 完成 |
| 5 | **eRA Commons** | 组织账户（Signing Official, SO）+ **PI 个人账户** | 1–2 周 | PI 账户由公司 SO 创建；NIH 所有后续沟通都在这里 |

> **最常见的失败**：截止日前一周才开始注册，SAM 核验没通过 ⇒ 错过这一轮，等下一轮（4 个月后）。
> **截止日规则**：提交在当地时间下午 5 点截止，**系统报错须在截止日前修正**。务必**至少提前 3–5 天提交**，留出修正错误的时间。

---

## 4. 找到合适的主题和机构

### 4.1 NIH 的申请入口

| 类型 | 说明 |
| :--- | :---: |
| **Omnibus / Parent Solicitation（综合征集 / 母公告）** | NIH 每年发布的 SBIR/STTR 总公告，涵盖所有参与 IC 的研究兴趣；**大多数申请走这条路**，主题自选 |
| **Targeted NOFO（定向公告）** | 针对特定主题（如 AI 工具、诊断、罕见病），金额或条件可能不同 |
| **Contract Solicitation（合同征集）** | 每年一次，NIH/CDC 指定具体任务，按合同而非 grant 执行 |

- 每个 IC 都公布自己的 **SBIR/STTR program description（研究兴趣说明）**。先找到**最贴合的 IC**（如 NHGRI 基因组学工具、
  NCI 癌症、NIA 衰老/阿尔茨海默、NIGMS 通用方法），再读它的研究兴趣。
- **NIH SEED**（Small Business Education and Entrepreneurial Development，NIH 小企业教育与创业发展办公室）是 NIH SBIR 的门户网站，
  有申请指南、视频课程、往期资助统计。
- **NIH RePORTER**：搜索**已获资助项目**（选 Activity code R43/R44/R41/R42），看同领域公司拿了什么、谁是 PO、哪个 study section 评审。
  **这是最被低估的情报工具。**

| Activity code（项目代码） | 含义 |
| :--- | :---: |
| **R43** | SBIR Phase I |
| **R44** | SBIR Phase II 或 Fast-Track |
| **R41** | STTR Phase I |
| **R42** | STTR Phase II 或 Fast-Track |
| U43/U44 | 合作协议型 SBIR（NIH 深度参与） |

### 4.2 其他机构（简表）

| 机构 | 形式 | 特点 | 适合 |
| :--- | :---: | :---: | :---: |
| **NSF**（美国国家科学基金会） | Grant | **先提交 Project Pitch（项目简介，几页）获邀请后才能正式申请**；重视技术风险和广泛商业影响，**不资助临床研究** | 平台技术、AI/软件、研究工具 |
| **DoD**（国防部，含 CDMRP/DHA/Army） | **Contract（合同）为主** | 按 **topic（具体课题）** 竞标，周期短、要求明确 | 军事医学、传染病、创伤 |
| **DOE**（能源部） | Grant | 基因组学（如生物能源、微生物组学）有主题 | 环境/微生物基因组 |
| **CDC / FDA**（HHS 内） | 合同/grant | 主题较少 | 公共卫生检测、监管科学 |
| **USDA** | Grant | 农业、动物健康 | 农业基因组 |

> **规则**：**同一项工作不得同时被两个机构资助（重复资助）**。可以就同一主题向多个机构申请，但须在申请中披露，
> 如果两个都中，必须放弃一个。

---

## 5. 申请书的结构（NIH，以 Phase I 为例）

### 5.1 组件与页数限制

| 部分 | 页数 | 作用 |
| :--- | :---: | :---: |
| **Project Summary/Abstract（摘要）** | 30 行 | 公开发布；评审最先读 |
| **Project Narrative（公共健康意义陈述）** | 3 句 | 面向公众的健康意义 |
| **Specific Aims（具体目标）** | **1 页** | **最重要的一页**，决定评审对整份申请的第一印象 |
| **Research Strategy（研究策略）** | **Phase I 6 页**；Phase II / Fast-Track **12 页** | Significance、Innovation、Approach |
| **Commercialization Plan（商业化计划）** | **12 页**（Phase II / Fast-Track 必须；Phase I 不需要） | 市场、竞争、IP、财务、团队 |
| Biosketch（个人简历） | 每人 5 页 | NIH 统一格式（SciENcv 生成） |
| Budget & Justification（预算与说明） | — | 详见 §6 |
| Letters of Support（支持信） | 无上限但应精简 | **潜在客户、合作者、顾问**——证明需求真实 |
| Facilities & Equipment（设施与设备） | — | 证明有条件完成 |
| **Data Management and Sharing Plan（数据管理与共享计划，DMS）** | 2 页 | 2023 年起所有 NIH 申请都必须有 |
| Human Subjects / Vertebrate Animals | 依情况 | 涉及人体样本（包括去识别化样本）须认真判定 |
| SBIR/STTR Information form | — | 含 SBC Control ID、商业化历史等 |
| **Introduction（引言）** | 1 页 | **仅 resubmission（重新提交，A1）**用来回应上一轮评审意见 |

### 5.2 Specific Aims 一页的标准结构

```
第 1 段  问题与缺口（gap）：疾病/研究负担 → 现有方法的具体不足（用数字）
第 2 段  我们的解决方案：技术是什么、为什么能解决、公司已有的初步数据（preliminary data）
第 3 段  本期目标（Overall objective）+ 假设（hypothesis）
Aim 1   ……   ——— 每个 Aim 带可量化的成功标准（milestone）
Aim 2   ……
第末段  预期成果与 Phase II / 商业化路线（一句话说明下一步和最终产品）
```

**Phase I 的 Aim 必须是"可行性"，不能是"完整产品开发"**。好里程碑的样子：

| 差的里程碑 | 好的里程碑 |
| :--- | :---: |
| "开发一个分析工具" | "在 3 个公开数据集 + 2 个内部数据集上，检测灵敏度 ≥ 90%，假阳性率 ≤ 5%，与金标准 X 的一致性 κ ≥ 0.8" |
| "优化算法" | "单样本运行时间从 6 小时降到 ≤ 30 分钟（16 核），内存 ≤ 32 GB" |
| "验证方法" | "在 n = 40 例样本的独立验证集上，AUC ≥ 0.85（95% CI 下限 ≥ 0.75）" |

> 评审要回答的问题是："**如果这些里程碑达成，是否足以支持投入 200 万美元做 Phase II？**"

### 5.3 Research Strategy 写作要点

1. **Significance（重要性）**：痛点 + 市场需求 + 对健康的影响。**不要写成文献综述**，要写成"这个问题为什么现在值得花纳税人的钱解决"。
2. **Innovation（创新性）**：与现有方法（包括竞品）逐条对比，**一张对比表**最有效。
3. **Approach（方法）**：
   - 每个 Aim：Rationale → 实验/计算设计 → **预期结果** → **潜在问题与替代方案（potential pitfalls & alternative strategies）** → 里程碑。
   - **Rigor（严谨性）**：样本量依据、对照、盲法、统计方法、生物学变量（性别等）——NIH 评审对此要求很高。
   - **时间表（Gantt 图）**：6–12 个月内能做完吗？过度承诺（overpromising）是 Phase I 最常见的扣分项。
4. **初步数据（preliminary data）**：Phase I 不强制，但**有初步数据的申请中标率明显更高**。

### 5.4 Commercialization Plan（Phase II 用）

NIH 指定的 6 个部分：

| 部分 | 要回答的问题 |
| :--- | :---: |
| Value of the SBIR/STTR Project, Expected Outcomes, and Impact | 产品是什么、解决谁的什么问题 |
| Company | 公司历史、团队、营收与融资情况 |
| Market, Customer, and Competition | **市场规模（TAM/SAM/SOM，总体/可服务/可获得市场）**、客户画像、竞品分析 |
| Intellectual Property（IP，知识产权） | 专利、许可、自由实施（FTO，freedom to operate）分析 |
| Finance Plan（融资计划） | Phase II 之后的资金从哪来（投资、收入、合作） |
| Revenue Stream（收入来源） | 定价、销售模式（软件订阅、按样本收费、授权） |

> **对服务型公司的提醒**：商业化计划要讲清"**SBIR 资助开发出的新产品**"如何产生**新增**收入，
> 而不是讲现有服务业务——评审会区分"公司本身的营收"和"本项目的商业化"。

---

## 6. 预算（Budget）

| 项目 | 说明 |
| :--- | :---: |
| Personnel（人员） | 按投入比例计算（person-months，人·月）；PI 须满足雇佣要求 |
| Consultants / Subawards（顾问 / 分包） | SBIR Phase I 外包合计 **≤ 1/3**（Phase II ≤ 1/2）；STTR 研究机构 ≥ 30% |
| Equipment（设备） | 单价 ≥ $5,000（2024 年 Uniform Guidance 调为 $10,000 **[待核实适用情况]**）；Phase I 购买大型设备须有充分理由 |
| Supplies, Sequencing, Cloud computing（耗材、测序、云计算） | 测序和计算成本要按样本数/核时（core-hours）列出明细 |
| **F&A / Indirect costs（间接费用）** | 有协商费率（negotiated rate）的用协商费率；没有的公司，NIH 对 SBIR 允许按一定比例申请（历史上常见 **最高 40%**）**[待核实当期规定]** |
| **Fee（利润/管理费）** | SBIR 特有：可在总成本（direct + F&A）基础上申请 **最多约 7%** 的费用——这是给公司的合法利润 |
| TABA | 可单列（见 §1.3） |

> **财务合规**：获资助后公司必须有能区分各项目成本的**会计系统**，可能面临审计。
> 首次获得 Phase II 前，NIH 可能要求做财务能力评估。建议从 Phase I 开始就按项目分账。

---

## 7. 评审流程（Peer Review）

### 7.1 时间线（以 9 月 5 日提交为例）

| 时间 | 事件 |
| :--- | :---: |
| 9 月 5 日 | 提交 |
| 9–10 月 | CSR（Center for Scientific Review，科学评审中心）分配 study section（评审组）和 IC |
| 次年 1–2 月 | **Study section 评审会**；数周后 eRA Commons 出 **Summary Statement（评审意见总结）** 和分数 |
| 次年 5 月 | **Advisory Council（顾问委员会）** 第二轮审查 |
| 次年 5–7 月 | **Just-in-Time（JIT，及时信息）** 补材料（IRB 批件、其他资助等）→ **Notice of Award（NoA，资助通知）** |

⇒ **从提交到拿钱约 8–10 个月**。资金规划（runway，现金跑道）必须按这个节奏做。

### 7.2 评分

- **Overall Impact（总体影响）**：**1（极好）–9（差）**，评审组均分 × 10 ⇒ **10–90 的 impact score**（越低越好）。
- 只有约前一半的申请会在会上讨论（**discussed**）；其余是 **ND（Not Discussed，未讨论）**，只给书面意见、没有总分。
- SBIR 申请**一般不出百分位排名（percentile）**，各 IC 按 impact score 和项目优先级决定资助；历史上 NIH SBIR Phase I 成功率约 **15–25%**（随 IC 和年份变化）。
- **评审标准**：传统五项是 Significance、Investigator(s)、Innovation、Approach、Environment；Phase II 另加商业化潜力。
  **NIH 从 2025 年起推行"简化评审框架"（Simplified Review Framework）**：重组为 ① Importance of the Research（研究重要性）、
  ② Rigor and Feasibility（严谨性与可行性）、③ Expertise and Resources（专业能力与资源）**[SBIR 的具体适用方式以当期 NOFO 为准]**。

### 7.3 评审结果的处理

| 结果 | 怎么办 |
| :--- | :---: |
| 分数好（大约 ≤ 30–35，因 IC 而异） | **联系 PO** 了解资助可能性，准备 JIT |
| 被讨论但分数一般 | 仔细读 Summary Statement，**按意见修改后提交 A1（resubmission，只允许一次）** |
| ND | 判断是"问题可修"还是"根本方向不被认可"；后者应作为新申请大幅改写 |

> **读 Summary Statement 的技巧**：区分"致命弱点"（fatal flaw，如可行性无法证明、PI 资格不足）和"可修弱点"（缺对照、时间表过满）。
> A1 的 1 页 Introduction 必须**逐条回应**，语气不辩解、用"我们已……"开头，并在正文里标出修改处。

---

## 8. 实操时间表（倒推）

| 截止日前 | 任务 |
| :--- | :---: |
| **4–6 个月** | 确定项目方向；查 RePORTER 找 IC/PO；内部资格自查（§2）；**开始全部注册（§3）** |
| **3 个月** | 写 Specific Aims 初稿；**给 PO 发邮件**（附 1 页 Aims，问"是否符合贵 IC 的研究兴趣"），约电话 |
| 2–3 个月 | 联系合作者、顾问、潜在客户，**请求 Letters of Support**（给对方草稿，方便签署） |
| 2 个月 | Research Strategy 初稿；补初步数据；预算框架 |
| 6 周 | 内部 + 外部模拟评审（mock review，最好请有 NIH 评审经验的人） |
| 4 周 | 完成全部组件；Biosketch、DMS Plan、设施说明、预算说明 |
| 2 周 | 定稿；格式检查（字体 ≥ 11 pt、页边距 ≥ 0.5 英寸、页数） |
| **3–5 天** | **提交**；在 eRA Commons 中查看组装好的申请图像（application image），修正报错 |

---

## 9. NIH 2025 年起的新规：AI 使用与申请数量（与我们直接相关）

1. **AI 生成内容**（NOT-OD-25-132，2025 年发布）：NIH 声明**主要由 AI 撰写的申请书不被视为申请人原创**；
   NIH 会使用检测手段，获资助后才发现的，可能视为研究不端（research misconduct）、追回资金或终止资助。**[细则以 NIH 官方通知为准]**
   - **可以**：用 AI 查文献线索、检查语法、整理格式、生成代码、做内部头脑风暴。
   - **不可以**：让 AI 写 Specific Aims、Research Strategy 的科学论证主体。
   - **评审端同样禁止**：评审人不得把申请书上传到 AI 工具（保密要求）。
2. **申请数量限制**：同一 PI 每个日历年最多提交 **6 份**申请（2025 年 9 月后的截止日开始执行）**[待核实是否适用于 SBIR 及具体口径]**。
3. **其他政策变化**：2025 年 NIH 在资助优先级、间接费用、外国合作方面有多项政策调整，部分仍在诉讼或变化中
   ⇒ **提交前一个月重新查看 NIH Guide 通知（grants.nih.gov/grants/guide）**。

---

## 10. 对生信/测序服务型公司的具体建议

| 问题 | 建议 |
| :--- | :---: |
| "我们做服务，能申请吗？" | 服务本身不能。可以申请**研发一个新工具或新方法**：例如新的变异检测算法、单细胞/空间分析软件、CRISPR 编辑验证的标准化流程与 QC 体系、某疾病的检测 panel + 分析流程 |
| 创新点怎么体现 | 与现有开源/商业工具**定量对比**（灵敏度、特异度、速度、成本）；用公开基准数据集（benchmark）证明 |
| 商业化路径 | 软件订阅（SaaS）、按样本收费的检测服务、对药企的授权（licensing）、与仪器厂商合作 |
| 初步数据从哪来 | 公开数据（GEO、SRA、TCGA、ENCODE）上的可行性结果；**客户数据只有在合同和知情同意允许、且客户书面同意后才能用**，并须去识别化 |
| 合适的 IC | NHGRI（基因组技术）、NCI（ITCR 等癌症信息学）、NIGMS（通用方法）、疾病相关 IC（按应用领域） |
| 团队短板 | 缺商业人员 ⇒ 在 Phase I 用顾问补足；Phase II 前补充商业化负责人 |
| 数据合规 | 涉及人类样本数据时，**IRB（Institutional Review Board，伦理审查委员会）判定**、去识别化、dbGaP 规则都要提前处理 |

---

## 11. 常见失败原因（评审意见里最常见的）

1. **Phase I 目标过大**：6 个月内要完成"开发 + 验证 + 临床试验"，评审直接判断不可行。
2. **没有可量化里程碑**："可行性"没有判定标准。
3. **创新性不足**：本质上是现有工具的组合，没有说清楚新在哪里。
4. **没有初步数据或初步数据太弱**。
5. **团队缺关键专长**：例如做临床检测却没有临床/监管顾问；做软件却没有软件工程人员。
6. **商业化不可信**：没有客户证据（支持信）、市场规模靠"全球 xx 市场 xx 亿美元"这种空泛数字。
7. **格式与合规问题**：注册未完成、页数超限、缺必要文件（DMS Plan、SBC 注册 PDF）——**这类问题会导致申请不进入评审**。
8. **与 IC 研究兴趣不匹配**：被分到不感兴趣的 IC 或不合适的 study section。可用 **Assignment Request Form（分配请求表）** 申请指定 IC 和评审组。

---

## 12. 一页清单（提交前逐项打勾）

- [ ] 资格：营利性、≤ 500 人、美方控股、PI 雇佣比例符合
- [ ] 注册：login.gov / SAM.gov（UEI 有效期内）/ SBA Registry PDF / Grants.gov / eRA Commons（组织 + PI）
- [ ] 外国关系披露已由公司管理层确认
- [ ] 已与 PO 沟通，确认 IC 匹配
- [ ] Specific Aims 1 页，每个 Aim 有量化里程碑
- [ ] Research Strategy 页数合规，包含 pitfalls & alternatives、rigor、时间表
- [ ] Letters of Support 齐全（合作者、顾问、潜在客户）
- [ ] 预算：人员比例、外包比例（≤ 1/3）、F&A、fee
- [ ] DMS Plan、Human Subjects 判定、设施说明
- [ ] Biosketch 用 SciENcv 生成
- [ ] 科学论证由团队本人撰写（AI 只做辅助）
- [ ] 至少提前 3–5 天提交，并在 eRA Commons 查看 application image

---

## 13. 术语表

| 英文 | 缩写 | 中文 |
| :--- | :---: | :---: |
| Small Business Innovation Research | SBIR | 小企业创新研究计划 |
| Small Business Technology Transfer | STTR | 小企业技术转移计划 |
| Small Business Administration | SBA | 美国小企业管理局 |
| Notice of Funding Opportunity | NOFO | 资助机会公告 |
| Principal Investigator | PI | 项目负责人 |
| Program Officer | PO | 项目官员（资助前后的主要联系人） |
| Scientific Review Officer | SRO | 科学评审官（负责组织评审） |
| Institute / Center | IC | NIH 下属研究所/中心 |
| Center for Scientific Review | CSR | 科学评审中心 |
| Unique Entity Identifier | UEI | 唯一实体标识符 |
| System for Award Management | SAM | 联邦奖励管理系统 |
| Authorized Organization Representative / Signing Official | AOR / SO | 授权组织代表 / 签字官员 |
| Facilities & Administrative costs | F&A | 设施与管理费（间接费用） |
| Technical and Business Assistance | TABA | 技术与商业辅助 |
| Data Management and Sharing Plan | DMS | 数据管理与共享计划 |
| Notice of Award | NoA | 资助通知 |
| Just-in-Time | JIT | 及时信息（资助前补充材料） |
| Summary Statement | — | 评审意见总结 |
| Not Discussed | ND | 未讨论（未进入会议评审） |
| Resubmission | A1 | 重新提交 |
| Non-dilutive funding | — | 非稀释性资金 |
| Freedom to Operate | FTO | 自由实施（不侵犯他人专利的分析） |
| Total / Serviceable / Obtainable Market | TAM / SAM / SOM | 总体 / 可服务 / 可获得市场 |

---

## 14. 官方资源

| 资源 | 网址 | 用途 |
| :--- | :---: | :---: |
| SBIR.gov | sbir.gov | 全部机构的主题、公司注册、项目状态 |
| NIH SEED | seed.nih.gov | NIH SBIR 指南、课程、联系人 |
| NIH Guide | grants.nih.gov/grants/guide | 所有 NOFO 与政策通知 |
| NIH RePORTER | reporter.nih.gov | 已资助项目检索（R43/R44/R41/R42） |
| SF424 (R&R) Application Guide | grants.nih.gov | 申请表逐项说明 |
| SAM.gov | sam.gov | 实体注册 |
| NSF SBIR（America's Seed Fund） | seedfund.nsf.gov | NSF Project Pitch |
</content>
</invoke>
<invoke name="Bash">
<parameter name="command">wc -c /home/gao/Utilities/company/SBIR/*.md; tail -c 300 /home/gao/Utilities/Bioinfo/protein_structure/Protein_structure_informatics_tutorial_1204_cn.md