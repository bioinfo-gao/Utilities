# Alzheimer's Disease (AD) Drug Development 教程

> 写作日期：2026-12-04　｜　预计阅读：约 60 分钟　｜　读者：有分子生物学/生信背景、但不做神经药物研发的研究者
> 术语约定：以英文为主，首次出现给中文译名（有通用译名才给）。
> **时效性声明**：本文的药物/试验状态以作者知识截止（2026 年中）为准。审批、医保覆盖、试验读出变化很快，
> 引用到正式文件前请到 FDA label、ClinicalTrials.gov、公司公告逐条核实。文中标 **[待核实]** 的是作者不确定的点。

---

## 0. 一页结论（先读这一页）

1. **AD 是第一个"病因假说 → 抗体药 → 获批 → 临床获益很有限"走完整条链路的神经退行性疾病。** 抗 amyloid 单抗
   **lecanemab（Leqembi）** 和 **donanemab（Kisunla）** 已获 FDA 完全批准，能清除脑内 amyloid plaque（淀粉样斑块），
   在 18 个月内把认知/功能下降减缓约 **25–35%**（绝对差值很小，例如 CDR-SB 差 0.45 分）。
2. **疗效窗口在早期**：只对 MCI due to AD（AD 所致轻度认知障碍）和 mild AD dementia（轻度 AD 痴呆）、且 amyloid 阳性的患者有效。
   ⇒ 药物研发的重心已前移到 **早诊（biomarker）** 和 **preclinical AD（临床前 AD）预防**。
3. **安全性主风险是 ARIA**（Amyloid-Related Imaging Abnormalities，淀粉样蛋白相关影像学异常），
   **APOE ε4 纯合子** 风险最高 ⇒ 用药前要做 APOE genotyping（基因分型）和 MRI 监测。
4. **Biomarker 革命改变了整个研发范式**：血液 **p-tau217** 检测已进入临床（2025 年首个血检获 FDA clearance），
   使筛选入组成本大幅下降；2024 年 NIA-AA（美国国家老龄化研究所–阿尔茨海默病协会）新标准把 AD 定义为**生物学实体**而非临床综合征。
5. **下一代方向**：tau 靶向（抗体、ASO 反义寡核苷酸）、**脑穿梭（brain shuttle）抗体**提高入脑效率、皮下给药、
   neuroinflammation（神经炎症，如 TREM2、小胶质细胞）、突触/代谢靶点，以及**联合用药（combination therapy）**。
   GLP-1 受体激动剂 semaglutide 的两项 III 期（EVOKE/EVOKE+）已于 2025 年底宣布未达到主要终点。

---

## 1. 疾病生物学速览：药物靶点从哪里来

### 1.1 两大病理标志（hallmarks）

| 标志 | 本质 | 产生方式 | 药物意义 |
| :--- | :---: | :---: | :---: |
| Amyloid plaque（淀粉样斑块） | 细胞外 Aβ（amyloid-β）聚集 | APP（amyloid precursor protein，淀粉样前体蛋白）被 β-secretase（BACE1）和 γ-secretase 依次切割，产生 Aβ40/Aβ42 | 已获批抗体的靶点 |
| Neurofibrillary tangle（神经原纤维缠结） | 细胞内过度磷酸化 tau 聚集 | MAPT 基因编码的 tau 被异常磷酸化、错误折叠、跨神经元传播（prion-like spread，类朊病毒传播） | 与认知下降相关性比 amyloid 更强，是下一代主战场 |

### 1.2 Amyloid cascade hypothesis（淀粉样蛋白级联假说）

```
APP 异常切割 → Aβ42 ↑ → 可溶性 oligomers（寡聚体）/ protofibrils（原纤维） → plaques
      → tau 过度磷酸化与传播 → 突触丢失 + 神经元死亡 → 认知下降
```

- **遗传学证据最硬**：常染色体显性 AD（ADAD，Autosomal Dominant AD，又称 familial AD 家族性 AD）的突变全部落在
  **APP、PSEN1、PSEN2**（后两者是 γ-secretase 的催化亚基）；**APP A673T**（Icelandic mutation，冰岛突变）降低 Aβ 生成并保护个体；
  Down syndrome（唐氏综合征，21 三体，APP 多一个拷贝）患者几乎全部出现 AD 病理。
- **时间轴**：Aβ 沉积比症状早 **15–20 年**，tau 扩散和神经退行紧随其后，症状最晚出现。
  ⇒ 这解释了为什么在已痴呆患者身上清除 amyloid 效果有限——"来得太晚"。

### 1.3 其他风险基因与通路（GWAS 视角）

| 基因 | 作用 | 研发启示 |
| :--- | :---: | :---: |
| APOE ε4（载脂蛋白 E ε4 等位基因） | 最强常见风险因子；杂合子风险约 3–4 倍，纯合子约 8–12 倍 | 疗效/ARIA 风险分层；APOE 本身也是靶点 |
| APOE ε2、APOE Christchurch（R136S） | 保护性；Christchurch 纯合子在 PSEN1 携带者中显著延迟发病 | 提示"改变 APOE 功能"可能有保护作用 |
| TREM2 R47H | 小胶质细胞受体功能缺失，风险约 2–3 倍 | 激动型 TREM2 抗体（如 AL002，II 期未达终点） |
| CD33、PLCG2、ABI3、SPI1 | 富集在 microglia（小胶质细胞）表达 | 神经炎症/免疫通路是真实的遗传驱动 |
| BIN1、PICALM、SORL1 | 内吞、APP 转运 | Endolysosomal（内体–溶酶体）通路 |

> **对生信研究者的提示**：AD GWAS 信号在 microglia 的 enhancer 里显著富集（单细胞 ATAC / eQTL 证据），
> 这是"小胶质细胞是因不是果"的主要依据。这也是单细胞/空间组学在 AD 研究中最活跃的领域。

### 1.4 Amyloid 的哪个形态是毒性实体？

这一点直接决定抗体设计，也是早期失败的主要原因：

| 抗体 | 主要结合的 Aβ 形态 | 结果 |
| :--- | :---: | :---: |
| solanezumab | **monomer（单体）** 可溶 Aβ | 多次 III 期失败（EXPEDITION 系列、A4 预防试验 2023） |
| bapineuzumab | N 端、plaque + 可溶 | III 期失败，ARIA 高 |
| gantenerumab | **aggregated（聚集态）** Aβ/plaque | GRADUATE I/II（2022）失败——剂量下的 plaque 清除不够 |
| aducanumab（Aduhelm） | plaque 和聚集态 | 2021 加速批准争议极大，2024 年 Biogen 停止商业化 |
| lecanemab（Leqembi） | **soluble protofibrils（可溶性原纤维）** 为主 | CLARITY AD 成功，获批 |
| donanemab（Kisunla） | **pyroglutamate-modified Aβ（N3pG，焦谷氨酸修饰 Aβ）**，只存在于已沉积 plaque | TRAILBLAZER-ALZ 2 成功，获批 |

**教训**：只结合单体的抗体会被外周大量 Aβ "吸干"（peripheral sink），脑内有效剂量不足；
能高效清除 plaque（positron emission tomography，PET，正电子发射断层成像，上降到 amyloid 阴性阈值以下）的抗体才看到临床获益。
**"plaque 清除深度"与"临床获益"的关联**是目前支持 amyloid 假说最有力的干预性证据。

---

## 2. 诊断框架与 Biomarker：药物研发的"测量尺"

### 2.1 AT(N) 框架 → 2024 NIA-AA Revised Criteria（修订诊断标准）

- **AT(N)**：**A** = Amyloid，**T** = Tau，**(N)** = Neurodegeneration（神经退行）。
- **2024 年 Alzheimer's Association workgroup 修订标准（Jack et al., 2024）** 的关键变化：
  - AD 定义为**生物学疾病**：Core 1 biomarker 异常即可诊断为 AD（即使无症状）。
  - **Core 1**（早期出现）：amyloid PET、CSF Aβ42/40、CSF p-tau181/Aβ42、CSF t-tau/Aβ42、**准确的血浆 p-tau217**。
  - **Core 2**（较晚，与进展相关）：tau PET、MTBR-tau243、非磷酸化 tau 片段等，用于**分期和预后**。
  - 增加了 **I（Inflammation）**、**V（Vascular，血管）**、**S（α-Synuclein，α-突触核蛋白）** 共病标记。
  - 生物学分期 A–D + 临床分期 0–6。
- ⚠ 争议：国际工作组（IWG）2024 年版坚持"无症状 amyloid 阳性者应称 at-risk，而不是 AD 患者"。
  这一分歧直接影响"预防性用药"的伦理与监管路径。

### 2.2 Biomarker 模态对照

| 模态 | 测什么 | 优点 | 缺点 | 研发中的角色 |
| :--- | :---: | :---: | :---: | :---: |
| Amyloid PET（florbetapir / florbetaben / flutemetamol） | 脑内 plaque 负荷，单位 **Centiloid（CL）** | 金标准、可定量 | 贵、辐射、可及性差 | 入组确认、**疗效 PD 指标**（plaque 清除） |
| Tau PET（flortaucipir） | 脑内 tau 缠结分布 | 与症状最相关，可分期 | 贵 | 分层入组（donanemab 用它分 low/medium vs high tau） |
| CSF（cerebrospinal fluid，脑脊液） | Aβ42/40、p-tau181、t-tau | 便宜于 PET，信息丰富 | 腰椎穿刺侵入性 | 入组、PD |
| **Plasma（血浆）p-tau217** | 血中磷酸化 tau 217 位点 | 便宜、可规模化，准确度接近 CSF | 受肾功能、共病影响，需两阈值灰区 | **预筛（pre-screening）**，大幅降低筛选失败率 |
| MRI | 萎缩（海马体积）、ARIA、微出血 | 结构信息 | 非特异 | **安全监测（ARIA）**、排除标准 |
| NfL（neurofilament light，神经丝轻链） | 轴突损伤 | 血液可测 | 非 AD 特异 | 神经退行/毒性 PD |
| GFAP（glial fibrillary acidic protein，胶质纤维酸性蛋白） | 星形胶质细胞活化 | 早期变化 | 非特异 | 炎症/进展标记 |

- **2025 年 5 月**：FDA clearance 了首个血液 AD 诊断检测 —— Fujirebio **Lumipulse G pTau217/β-Amyloid 1-42 Plasma Ratio**，
  用于 55 岁以上有认知症状的成人。之后 Roche 等公司的 p-tau217 血检也陆续获批/提交 **[具体进度待核实]**。
- **Centiloid 尺度**：0 CL ≈ 年轻无 amyloid 人群均值，100 CL ≈ 典型 AD 均值；
  一般 **< 24–30 CL 视为 amyloid 阴性**。donanemab 的"停药规则"就是基于 PET 降到阈值以下。

### 2.3 临床终点（endpoints）——读懂试验结果的关键

| 量表 | 全称 / 中文 | 范围 | 方向 | 备注 |
| :--- | :---: | :---: | :---: | :---: |
| **CDR-SB** | Clinical Dementia Rating – Sum of Boxes，临床痴呆评定量表–各项总分 | 0–18 | 越高越差 | 早期 AD 最常用主要终点；兼顾认知和功能 |
| ADAS-Cog13 | Alzheimer's Disease Assessment Scale – Cognitive subscale，阿尔茨海默病评估量表–认知分量表 | 0–85 | 越高越差 | 经典认知终点，早期人群地板效应 |
| ADCS-ADL / ADCS-MCI-ADL | Alzheimer's Disease Cooperative Study – Activities of Daily Living，日常生活能力 | 依版本 | 越高越好 | 功能终点 |
| **iADRS** | integrated Alzheimer's Disease Rating Scale，综合 AD 评定量表 | 0–144 | 越高越好 | ADAS-Cog13 + ADCS-iADL 合成；Lilly 用作主要终点 |
| MMSE | Mini-Mental State Examination，简易精神状态检查 | 0–30 | 越高越好 | 入组筛选用（通常 20–30 或 22–30） |
| PACC | Preclinical Alzheimer Cognitive Composite，临床前 AD 认知复合评分 | 复合 z 分数 | 越高越好 | 预防试验（无症状人群）的主要终点 |

> **如何解读"27% 减缓"**：这是**相对差**（药物组下降量 / 安慰剂组下降量）。
> CLARITY AD 中 18 个月 CDR-SB 安慰剂组恶化 1.66，药物组 1.21，**绝对差 0.45 分（满分 18）**。
> 关于"0.45 分是否有临床意义（MCID，minimal clinically important difference，最小临床重要差异）"的争论至今未停。
> 支持方的论点是：效应随时间累积，延长随访的开放标签数据显示差距持续扩大（但开放标签对照是外部对照，证据等级低）。

---

## 3. 已获批药物全景

### 3.1 Symptomatic therapies（对症治疗）—— 不改变病程

| 药物 | 机制 | 适应症阶段 | 获批 |
| :--- | :---: | :---: | :---: |
| donepezil（多奈哌齐） | AChEI（acetylcholinesterase inhibitor，乙酰胆碱酯酶抑制剂） | 轻–重度 | 1996 |
| rivastigmine（卡巴拉汀） | AChEI + BuChE 抑制 | 轻–中度（贴剂） | 2000 |
| galantamine（加兰他敏） | AChEI + nicotinic 受体变构调节 | 轻–中度 | 2001 |
| memantine（美金刚） | NMDA receptor antagonist（NMDA 受体拮抗剂） | 中–重度 | 2003 |
| donepezil + memantine 复方 | 联合 | 中–重度 | 2014 |
| brexpiprazole（依匹哌唑） | 多巴胺/5-HT 受体部分激动剂 | **AD 痴呆相关 agitation（激越）** | 2023 |
| suvorexant | orexin receptor antagonist（食欲素受体拮抗剂） | AD 患者失眠（label 扩展） | 2020 |

- 中国特有：**甘露特钠（GV-971, sodium oligomannate）** 2019 年在中国附条件批准（"脑–肠轴"机制），
  国际 III 期（GREEN MEMORY）于 2022 年提前终止，2024 年中国注册证到期未续 **[状态待核实]**。

### 3.2 Disease-modifying therapies（DMT，疾病修饰疗法）—— 抗 amyloid 单抗

| 项目 | lecanemab（Leqembi） | donanemab（Kisunla） |
| :--- | :---: | :---: |
| 公司 | Eisai / Biogen | Eli Lilly |
| 靶点 | Aβ soluble protofibrils | N3pG-Aβ（plaque 特异） |
| 关键 III 期 | CLARITY AD（n≈1,795） | TRAILBLAZER-ALZ 2（n≈1,736） |
| 主要终点 | CDR-SB，18 个月 | iADRS，76 周 |
| 疗效 | CDR-SB 相对减缓约 27%（绝对差 0.45） | low/medium tau 人群 iADRS 减缓约 35%；全人群约 22% |
| FDA 批准 | 2023-01 加速批准 → **2023-07 完全批准** | **2024-07 完全批准** |
| 给药 | IV（静脉）每 2 周；2025 年获批 **皮下 autoinjector（自动注射笔）用于维持期**（Leqembi Iqlik） | IV 每 4 周 |
| 疗程 | 持续给药（另有维持期方案） | **plaque 清除后可停药**（limited-duration，有限疗程） |
| ARIA-E 发生率（试验） | 约 12.6%（安慰剂 1.7%） | 约 24%（安慰剂 2%）；2025 年 label 更新为**改良滴定（modified titration）**方案以降低 ARIA |
| 警示 | Boxed warning（黑框警告）：ARIA，APOE ε4 纯合子风险最高 | 同 |

- **欧洲**：EMA 起初对 lecanemab 给出负面意见，复审后（2024-11）建议**仅限 APOE ε4 非纯合子**人群批准；
  donanemab 在欧盟也走了类似的"负面 → 复审 → 限定人群"路径（2025）。**这是同一份数据不同监管哲学的典型案例。**
- **中国**：lecanemab 于 2024 年 1 月在中国获批；donanemab 于 2024 年 12 月在中国获批 **[待核实]**。
- **美国支付方**：CMS（Centers for Medicare & Medicaid Services，美国联邦医保）对抗 amyloid 抗体采用
  **CED（Coverage with Evidence Development，附带证据收集的覆盖）**，需录入登记库 **[当前政策待核实]**。

### 3.3 Amyloid-Related Imaging Abnormalities（ARIA，淀粉样蛋白相关影像学异常）详解（为什么它主导了临床使用）

| 类型 | 影像 | 机制假说 | 临床 |
| :--- | :---: | :---: | :---: |
| **ARIA-E**（Edema/Effusion，水肿/渗出） | FLAIR MRI 高信号 | 抗体–amyloid 复合物清除时血管通透性增加 | 多数无症状，常见于前 3–4 次给药；少数头痛、意识模糊、癫痫，极少数致死 |
| **ARIA-H**（Hemosiderin，含铁血黄素沉积） | SWI/GRE 上微出血、表面铁沉积 | 血管壁 amyloid（CAA，cerebral amyloid angiopathy，脑淀粉样血管病）被清除后血管脆性增加 | 偶有大出血；**抗凝药使用者风险升高** |

- **APOE ε4 剂量效应**：纯合子 ARIA-E 发生率约为非携带者的 3–4 倍（lecanemab 试验中纯合子约 33%）。
- **监测**：基线 MRI + 前几次给药前 MRI；按 ARIA 严重度暂停/终止。
- **研发启示**：降低 ARIA 是下一代抗体的主要差异化方向——脑穿梭抗体（更多药入脑、更少 Fc 介导的血管周围炎症）、
  调整剂量滴定、皮下给药降低峰浓度。

---

## 4. 研发管线：方向、代表分子、失败教训

> 年度权威综述：**Cummings et al., "Alzheimer's disease drug development pipeline"**（每年发表于
> *Alzheimer's & Dementia: TRCI*）。2025 版统计约 **138 个药物、182 项临床试验**，其中约 3/4 为 disease-modifying therapies（DMT，疾病修饰疗法）。
> 方法：系统检索 ClinicalTrials.gov，按 **CADRO**（Common Alzheimer's Disease Research Ontology）靶点类别分类。

### 4.1 管线靶点分类（按 CADRO）

| 类别 | 代表分子（示例） | 现状/要点 |
| :--- | :---: | :---: |
| **Amyloid** | trontinemab（Roche，Brainshuttle™，TfR1 介导入脑）；remternetug（Lilly，皮下）；ALZ-801 / valiltramiprosate（Aβ 寡聚抑制，口服） | trontinemab II 期显示极快的 plaque 清除和低 ARIA，**2025 年启动 III 期 TRONTIER 1/2**；ALZ-801 III 期 APOLLOE4（APOE4 纯合子）未达主要终点 |
| **Tau** | 抗体：E2814（etalanetug）、bepranemab、posdinemab；**ASO：BIIB080（MAPT antisense）**；小分子聚集抑制剂 | 早期 tau 抗体（gosuranemab、semorinemab、tilavonemab）多数失败 ⇒ 转向**中段/MTBR 表位**和**减少 tau 表达**（ASO） |
| **Neuroinflammation（神经炎症）** | TREM2 激动抗体、NLRP3 抑制剂、masitinib | AL002（TREM2）II 期 INVOKE-2 失败；方向仍被遗传学强力支持 |
| **Synaptic plasticity / neuroprotection（突触可塑性/神经保护）** | 各种受体调节剂 | 历史失败率最高 |
| **Metabolism / bioenergetics（代谢/能量）** | **GLP-1 RA semaglutide**；胰岛素鼻喷 | **EVOKE / EVOKE+ III 期（Novo Nordisk）2025-11 宣布未减缓进展** |
| **Vascular（血管）** | 降压、抗血小板 | 多为再利用（repurposing） |
| **Gene therapy / APOE** | AAV-APOE2、APOE 抗体、LX1001 | 早期 |
| **Neuropsychiatric symptoms（神经精神症状）** | xanomeline-trospium（KarXT，Cobenfy）用于 AD 精神病（ADEPT 系列）；AXS-05 用于 agitation | 对症管线，商业价值大 |
| **Sigma-1 等** | blarcamesine（Anavex） | EMA 2025 年给出负面意见 **[复审结果待核实]** |

### 4.2 失败史提炼（"为什么 AD 是药物研发坟场"）

1998–2017 年间 AD 药物临床失败率常被引用为 **> 99%**。主要原因：

| 失败模式 | 案例 | 教训 |
| :--- | :---: | :---: |
| **靶点验证不足 / 机制错误** | 各种神经递质调节剂 | 遗传学支持的靶点成功率显著更高 |
| **干预时机太晚** | 早期 amyloid 抗体在中度 AD 中测试 | 前移到 MCI/轻度/临床前 |
| **入组人群未经 biomarker 确认** | bapineuzumab、solanezumab 早期试验中 **约 1/4–1/3 入组者 amyloid 阴性** | 现在 amyloid PET/CSF/血检确认是标配 |
| **靶点结合不足（剂量不够）** | gantenerumab | 必须有 **target engagement（靶点结合）** 的 PD 证据，plaque 降到阈值以下 |
| **机制性毒性** | **BACE1 抑制剂**（verubecestat、atabecestat、lanabecestat、umibecestat）——**认知反而轻度恶化**、肝毒性；**γ-secretase 抑制剂 semagacestat**——认知恶化、皮肤癌（Notch 抑制） | 酶靶点有大量非 APP 底物；"减少 Aβ 生成"在临床上走不通 |
| **终点噪声大、样本量不足** | 多数 II 期 | 早期 AD 18 个月安慰剂组仅恶化 ~1.5 CDR-SB 分，需要大样本 |
| **单一数据集事后分析** | aducanumab：两项相同设计 III 期（EMERGE 阳性、ENGAGE 阴性），基于高剂量亚组事后分析申报 | 事后分析不能替代预设分析；监管与支付方信任代价巨大 |

### 4.3 预防试验（prevention trials）

| 试验 | 人群 | 药物 | 结果/状态 |
| :--- | :---: | :---: | :---: |
| A4 | 无症状 amyloid 阳性老人 | solanezumab | 2023 失败 |
| **AHEAD 3-45** | 无症状，amyloid 中/高水平 | lecanemab | 进行中，预计 2027+ 读出 |
| **TRAILBLAZER-ALZ 3** | 无症状，血浆 p-tau217 升高 | donanemab | 进行中；**全程用血检入组、远程评估**——试验设计的范式创新 |
| DIAN-TU | ADAD 突变携带者 | gantenerumab、solanezumab；后续 tau/联合臂 | gantenerumab 开放标签扩展提示早用可能延迟发病 |
| API ADAD Colombia | PSEN1 E280A 大家族 | crenezumab | 未达终点 |
| API Generation | APOE ε4 纯合子 | umibecestat / CAD106 | 因 BACE 抑制剂认知恶化而终止 |

---

## 5. 药物研发全流程：放到 AD 语境里

### 5.1 一般药物研发阶段

```
Target ID/validation（靶点发现与验证）
  → Hit-to-lead / Lead optimization（先导化合物发现与优化）
  → Preclinical（临床前：药理、PK/PD、GLP 毒理）
  → IND（Investigational New Drug，新药临床试验申请）
  → Phase 1（安全/PK，健康志愿者或患者）
  → Phase 2（剂量探索、概念验证 PoC, proof of concept）
  → Phase 3（确证性疗效，1,500–2,000 人、18 个月起）
  → NDA/BLA（New Drug Application / Biologics License Application，新药/生物制品上市申请）
  → Post-marketing（Phase 4、上市后安全监测、注册登记）
```

AD 的特殊性：**周期长、成本高**。一个 DMT 从 IND 到获批常需 **10–15 年**；
一项早期 AD III 期试验（1,800 人 × 18 个月 + 筛选）花费常以 **数亿美元** 计，其中**筛选失败**（screen failure，
amyloid 阴性被排除）曾占很大比例——这正是血检预筛的价值所在。

### 5.2 临床前模型（Preclinical models）及其局限

| 模型 | 特点 | 局限 |
| :--- | :---: | :---: |
| 转基因小鼠（APP/PS1、5xFAD、3xTg-AD） | 过表达人突变 APP/PSEN1，快速出 plaque | 过表达假象；**几乎不出现神经元大量死亡**；tau 病理需额外转基因 |
| Knock-in 小鼠（App^NL-G-F 等） | 内源启动子、生理水平表达 | 病理仍较轻 |
| tau 模型（P301S、PS19） | MAPT 突变（实为 FTD 突变） | 并非 AD tau 病理 |
| **人 iPSC（induced pluripotent stem cell，诱导多能干细胞）衍生神经元/小胶质细胞/类器官（organoids）** | 人遗传背景，可做 APOE 同基因系 | 成熟度不足、缺乏衰老特征 |
| 非人灵长类 | 更接近人 | 成本、伦理 |

> **反复验证的结论**：小鼠模型上"治愈 AD"的化合物有几百个，**转化成功率极低**。
> 现在更看重：**人类遗传学支持 + 人体 biomarker 上的 target engagement**。

### 5.3 典型早期 AD III 期试验设计要素

| 要素 | 常见设置 |
| :--- | :---: |
| 人群 | 50–90 岁，MCI due to AD 或 mild AD dementia；MMSE 20/22–30；**amyloid 阳性**（PET 或 CSF，现在可用血检预筛） |
| 分层 | APOE ε4 携带状态、临床分期、地区；donanemab 还按 **tau PET 负荷**分层 |
| 设计 | 随机、双盲、安慰剂对照，1:1，18 个月（72–78 周），之后 **OLE（open-label extension，开放标签扩展）** |
| 主要终点 | CDR-SB 或 iADRS |
| 关键次要终点 | ADAS-Cog13、ADCS-MCI-ADL、amyloid PET（Centiloid） |
| 安全 | 定期 MRI 监测 ARIA；排除 > 4 个微出血、明显 CAA、抗凝治疗（各试验不同） |
| 统计 | MMRM（mixed model for repeated measures，重复测量混合模型）为主；预设的多重性控制（multiplicity control，如层级检验） |
| 揭盲问题 | ARIA 需要停药/MRI 处理，可能造成 **functional unblinding（功能性揭盲）** ⇒ 敏感性分析 |

### 5.4 监管路径（FDA）

| 路径 | 含义 | AD 中的使用 |
| :--- | :---: | :---: |
| **Accelerated Approval（加速批准）** | 基于"合理可能预测临床获益"的 **surrogate endpoint（替代终点）**——这里是 amyloid PET 清除 | aducanumab（2021）、lecanemab（2023-01）、donanemab 起初也申请过但被要求完整数据 |
| Traditional/Full Approval（完全批准） | 基于临床终点的确证性数据 | lecanemab（2023-07）、donanemab（2024-07） |
| Breakthrough Therapy（突破性疗法认定） | 早期证据显示较现有疗法显著改善 | 多个抗体 |
| Fast Track（快速通道） | 严重疾病 + 未满足需求，滚动提交 | 很多 AD 项目 |
| Priority Review（优先审评） | 6 个月审评 | — |
| Advisory Committee（专家咨询委员会） | 非约束性投票 | aducanumab 咨询委员会投票几乎全部反对、FDA 仍批准 ⇒ 多名委员辞职 |

> **FDA 2024 年早期 AD 指南草案（Early Alzheimer's Disease: Developing Drugs for Treatment）**：
> 对于无症状/极早期人群，接受**单一认知终点**或**综合终点**，并讨论了 biomarker 作为替代终点的条件。

---

## 6. 现在和未来的研发主题（2025–2026）

1. **递送：Brain shuttle（脑穿梭）**。抗体入脑比例仅约 0.1–0.2%。通过结合 **TfR1（transferrin receptor 1，转铁蛋白受体 1）**
   或 CD98hc 跨血脑屏障（BBB，blood–brain barrier）的 receptor-mediated transcytosis（受体介导的转胞吞），
   可将脑内暴露提高数倍到数十倍，以更低剂量清除 plaque、降低 ARIA。代表：trontinemab（Roche）；
   多家公司的 TfR/CD98 平台（Denali 的 TfR 平台等）。
2. **给药方式**：皮下注射（lecanemab 维持期 autoinjector、remternetug）→ 从输液中心走向居家治疗，
   这是**可及性**的决定因素，不只是便利。
3. **疗程**：donanemab 的"清除后停药"与 lecanemab 的"持续维持"代表两种策略；
   停药后 plaque 再积累速度、何时需要再给药是开放问题。
4. **Tau 靶向**：重心在 **MTBR（microtubule-binding region，微管结合区）表位抗体**（阻断细胞间传播的"种子"）
   和 **ASO 降低总 tau 表达**（BIIB080 在 Ib 期显示 CSF tau 与 tau PET 下降）。
5. **Combination therapy（联合疗法）**：类似肿瘤/HIV 的思路——抗 amyloid 打底 + tau/炎症药物；
   DIAN-TU、AHEAD 等平台开始引入联合臂。
6. **Precision medicine（精准医学）**：按 APOE、tau 负荷、共病（α-synuclein、TDP-43、血管病）分层。
   **约半数临床诊断 AD 的患者尸检有混合病理**，这是疗效被稀释的原因之一。
7. **Blood-based biomarker 驱动的分散化试验**：TRAILBLAZER-ALZ 3 是代表——
   从社区大规模血检筛选，远程认知评估，显著降低入组成本。
8. **AI / 数字生物标志物**：语音、步态、数字认知测试、视网膜成像；用多组学 + 电子病历做 **drug repurposing（老药新用）**
   （如真实世界数据中某些疫苗——带状疱疹疫苗 shingles vaccine——与痴呆风险下降相关的自然实验研究）。

---

## 7. 生信/计算方向能在哪里切入

| 环节 | 数据类型 | 典型分析 | 公共资源 |
| :--- | :---: | :---: | :---: |
| 靶点发现 | GWAS、eQTL、snRNA-seq / snATAC-seq | Fine-mapping、colocalization（共定位）、cell-type enrichment（如 LDSC、MAGMA）、Mendelian randomization（孟德尔随机化） | IGAP / EADB GWAS、AMP-AD、**ROSMAP**、Mayo、MSBB |
| 靶点优先级 | 多组学 + 文献 | 网络分析、遗传支持评分 | **Agora（AMP-AD 提名靶点门户）**、Open Targets |
| 细胞机制 | snRNA-seq、空间转录组 | Disease-associated microglia（DAM，疾病相关小胶质细胞）状态、细胞间通讯、pseudobulk DE | SEA-AD（Seattle Alzheimer's Disease Brain Cell Atlas） |
| Biomarker | Proteomics（SomaScan、Olink）、metabolomics | 血浆蛋白组预测 amyloid/tau 状态、分类器 | ADNI、GNPC（Global Neurodegeneration Proteomics Consortium） |
| 试验分析 | 纵向临床量表 | MMRM、疾病进程建模（disease progression modeling） | ADNI、A4/LEARN |
| 影像 | PET/MRI | Centiloid 标准化、SUVR、tau 分期（Braak） | ADNI、OASIS |
| 药物重定位 | 转录组 signature + 药物扰动 | Connectivity Map（CMap）反向匹配 | LINCS L1000 |

> **方法学提醒**（与你日常工作相关）：
> 1. 人脑 snRNA-seq 的样本单位是**捐献者**，不是细胞——DE 一定要做 donor 级 pseudobulk，否则 p 值会被细胞数放大成千上万倍。
> 2. 尸检组织的 **PMI（post-mortem interval，死后间隔）**、RIN、年龄、性别、APOE 是必须进模型的协变量。
> 3. 终末期尸检样本反映的是**疾病终点**，难以区分因果；遗传学（GWAS + eQTL 共定位）才是因果方向的证据来源。

---

## 8. 自测题（10 分钟）

1. 为什么 solanezumab 失败而 lecanemab 成功？从结合的 Aβ 形态解释。
2. CLARITY AD 的 "27% slowing" 和 "−0.45 CDR-SB" 是什么关系？哪个更能体现临床意义？
3. 为什么 BACE1 抑制剂会让认知变差？这给"酶靶点"研发什么启示？
4. APOE ε4 纯合子对抗 amyloid 抗体意味着什么？EMA 为什么限定批准人群？
5. 血浆 p-tau217 如何改变 III 期试验的成本结构？
6. 如果用 snRNA-seq 比较 AD 与对照的小胶质细胞，为什么必须做 pseudobulk？

<details>
<summary>参考答案要点</summary>

1. solanezumab 结合单体，被外周 Aβ 中和、脑内 plaque 不降；lecanemab 结合可溶性原纤维、能显著清除 plaque。
2. 0.45 是 18 个月的绝对差；27% 是相对于安慰剂恶化量（1.66）的比例。绝对差直接对应患者能感知的变化，相对值依赖安慰剂组进展速度。
3. BACE1 有众多非 APP 生理底物（如突触相关蛋白），完全抑制损害突触功能；启示：酶靶点要评估全部底物谱，部分抑制可能更可取。
4. ARIA 风险最高（ARIA-E 约 1/3）；EMA 认为该人群获益–风险比不利，所以仅批准非纯合子人群。
5. 以低成本血检替代大量 PET/CSF 预筛，筛选失败率和每例入组成本大幅下降，也使无症状人群的大规模筛查成为可能。
6. 同一捐献者的细胞不是独立重复，以细胞为单位会造成伪重复（pseudoreplication），严重低估方差、夸大显著性。
</details>

---

## 9. 术语表（Glossary）

| 英文 | 缩写 | 中文 |
| :--- | :---: | :---: |
| Alzheimer's disease | AD | 阿尔茨海默病 |
| Mild cognitive impairment | MCI | 轻度认知障碍 |
| Amyloid-β | Aβ | β-淀粉样蛋白 |
| Amyloid precursor protein | APP | 淀粉样前体蛋白 |
| Presenilin 1/2 | PSEN1/2 | 早老素 1/2 |
| Microtubule-associated protein tau | MAPT / tau | 微管相关蛋白 tau |
| Apolipoprotein E | APOE | 载脂蛋白 E |
| Amyloid-related imaging abnormalities – edema / hemosiderin | ARIA-E / ARIA-H | 淀粉样蛋白相关影像学异常–水肿 / 含铁血黄素沉积 |
| Cerebral amyloid angiopathy | CAA | 脑淀粉样血管病 |
| Disease-modifying therapy | DMT | 疾病修饰疗法 |
| Cerebrospinal fluid | CSF | 脑脊液 |
| Positron emission tomography | PET | 正电子发射断层扫描 |
| Neurofilament light chain | NfL | 神经丝轻链 |
| Pharmacokinetics / Pharmacodynamics | PK / PD | 药代动力学 / 药效动力学 |
| Target engagement | — | 靶点结合（药物确实作用到靶点的证据） |
| Surrogate endpoint | — | 替代终点 |
| Investigational New Drug | IND | 新药临床试验申请 |
| Biologics License Application | BLA | 生物制品上市许可申请 |
| Accelerated approval | — | 加速批准 |
| Open-label extension | OLE | 开放标签扩展期 |
| Antisense oligonucleotide | ASO | 反义寡核苷酸 |
| Blood–brain barrier | BBB | 血脑屏障 |
| Transferrin receptor 1 | TfR1 | 转铁蛋白受体 1 |
| Autosomal dominant AD | ADAD | 常染色体显性遗传 AD |
| Minimal clinically important difference | MCID | 最小临床重要差异 |
| Mixed model for repeated measures | MMRM | 重复测量混合模型 |

---

## 10. 延伸阅读（建议顺序）

1. van Dyck CH et al. *Lecanemab in Early Alzheimer's Disease.* **NEJM** 2023（CLARITY AD）。
2. Sims JR et al. *Donanemab in Early Symptomatic Alzheimer Disease.* **JAMA** 2023（TRAILBLAZER-ALZ 2）。
3. Jack CR Jr et al. *Revised criteria for diagnosis and staging of Alzheimer's disease.* **Alzheimer's & Dementia** 2024。
4. Cummings J et al. *Alzheimer's disease drug development pipeline: 2025.* **Alzheimer's & Dementia: TRCI** 2025。
5. Karran E, De Strooper B. *The amyloid hypothesis in Alzheimer disease: new insights from new therapeutics.* **Nat Rev Drug Discov** 2022。
6. FDA labels：Leqembi、Kisunla（在 Drugs@FDA 查最新版，ARIA 与 APOE 部分最常更新）。
</content>
</invoke>
