# Protein Structure Informatics（蛋白质结构信息学）实战教程与阿尔茨海默病（AD）专题指南

---

## 第一部分：Protein Structure Informatics 1小时核心基础

### 课程时间分配表

| 模块 | 主题 | 建议用时 | 核心目标 |
| :--- | :--- | :--- | :--- |
| **Module 1** | **Structural Hierarchy & Data Formats**（结构层级与数据格式） | 10 min | 理解蛋白质空间结构及 PDB/mmCIF 文件解析 |
| **Module 2** | **Databases & Visualization**（核心数据库与可视化） | 15 min | 掌握 PDB 数据库检索及 PyMOL/ChimeraX 基础操作 |
| **Module 3** | **Structure Alignment & Comparison**（结构比对与评估） | 15 min | 理解同源建模原理及 RMSD、TM-score 评估指标 |
| **Module 4** | **AI Structure Prediction & Design**（AI 结构预测与设计） | 20 min | 掌握 AlphaFold 原理、pLDDT 解读及前沿工具 |

---

### Module 1: Structural Hierarchy & Data Formats（结构层级与数据格式）— 10 min

#### 1.1 蛋白质的四个结构层级
* **Primary Structure（一级结构）**：氨基酸（Amino Acid）的线性排列序列，由肽键（Peptide Bond）连接。
* **Secondary Structure（二级结构）**：局部主链原子通过氢键（Hydrogen Bond）形成的规则折叠，主要包括 α-helix（α-螺旋）、β-sheet（β-折叠）以及 Loop / Turn（无规卷曲/转角）。
* **Tertiary Structure（三级结构）**：单条多肽链在三维空间中的完整折叠构象，由疏水相互作用（Hydrophobic Interaction）、二硫键（Disulfide Bond）等维持。
* **Quaternary Structure（四级结构）**：多条独立多肽链（即 Subunit，亚基）组装形成的蛋白质复合物（Protein Complex）。

#### 1.2 核心空间几何参数
* **Dihedral Angles / Torsion Angles（二面角/扭转角）**：决定蛋白质主链构象的三个关键旋转角：
  * φ (Phi)：$N - C_\alpha$ 键的旋转角。
  * ψ (Psi)：$C_\alpha - C$ 键的旋转角。
  * ω (Omega)：肽键（C - N）的旋转角（通常为 180°，呈反式平面构象）。
* **Ramachandran Plot（拉氏构象图）**：以 φ 为横坐标、ψ 为纵坐标的二维散点图。由于空间位阻（Steric Hindrance），氨基酸残基只能落在特定区域（如 α-螺旋区、β-折叠区），常用于评估蛋白质三维结构的物理合理性。

#### 1.3 结构数据存储格式
* **PDB Format (`.pdb`)**：经典的纯文本格式，按行记录原子坐标（`ATOM` 行）、异质原子（`HETATM` 行，如配体、水分子）及实验信息。受限于列宽，无法存储超大分子复合物（超过 99,999 个原子）。
* **mmCIF / PDBx (`.cif`)**：现代标准格式（Macromolecular Crystallographic Information File），采用键值对（Key-Value）和表格结构，支持超大复合物，也是目前 PDB 数据库和 AlphaFold 的默认输出格式。

---

### Module 2: Databases & Visualization（核心数据库与可视化）— 15 min

#### 2.1 三大核心数据库
1. **RCSB PDB (Protein Data Bank，蛋白质数据库)**：全球最大的实验解析生物大分子三维结构数据库（收录 X-ray 晶体衍射、Cryo-EM 冷冻电镜、NMR 核磁共振解析的结构）。
2. **AlphaFold Protein Structure Database (AFDB)**：由 DeepMind 与 EMBL-EBI 联合发布，包含超过 2 亿个蛋白质的 AI 预测结构。
3. **CATH & SCOPe**：蛋白质结构域分类数据库，按折叠类型（Fold）、超家族（Superfamily）对已知结构进行层级归类。

#### 2.2 实操演练：结构获取与可视化（10 min 动手）
推荐使用 **PyMOL** 或 **UCSF ChimeraX**（或网页版 Mol* Viewer）：
1. **获取数据**：访问 RCSB PDB 官网，搜索框输入 PDB ID（例如 `1A3N`，人类血红蛋白），下载 `.cif` 或 `.pdb` 文件。
2. **加载与渲染（以 PyMOL 命令行为例）**：
   ```text
   fetch 1a3n                  # 直接从网络下载并加载结构
   hide everything             # 隐藏所有默认显示
   show cartoon                # 以卡通飘带模式（Cartoon）显示二级结构
   color spectrum              # 按 N 端到 C 端彩虹渐变着色
   select heme, resn HEM       # 选中血红素（Heme）配体
   show sticks, heme           # 以棍棒模型（Sticks）显示配体
   ```
3. **Surface（表面模型）分析**：输入 `show surface` 可观察蛋白质表面的结合口袋（Binding Pocket）及静电势分布。

---

### Module 3: Structure Alignment & Comparison（结构比对与评估）— 15 min

在结构信息学中，序列相似度低（<20%，即 Twilight Zone 暮光区）的蛋白质仍可能具有高度相似的三维折叠。

#### 3.1 结构叠合与核心指标
* **Superposition / Structural Alignment（结构叠合/结构比对）**：通过刚体变换（平移和旋转）将两个蛋白质的三维坐标在空间上对齐。
* **RMSD (Root-Mean-Square Deviation，均方根偏差)**：
  $$\text{RMSD} = \sqrt{\frac{1}{N} \sum_{i=1}^{N} \delta_i^2}$$
  衡量两个结构对应原子（通常只计算主链 $C_\alpha$ 原子）之间的平均空间距离（单位：Å，埃）。**RMSD 越小，结构越相似**（通常 $< 2.0\text{ \AA}$ 认为高度相似）。
  * *局限性*：对局部柔性区域（如长 Loop 区的摆动）极其敏感，且受蛋白质长度影响。
* **TM-score (Template Modeling Score，模板建模评分)**：范围在 $(0, 1]$ 之间，消除了蛋白质长度的影响，对全局拓扑结构更敏感：
  * TM-score > 0.5：两个蛋白质极大概率具有相同的折叠类型（Fold）。
  * TM-score < 0.17：随机无关联的两个结构。

#### 3.2 常用结构比对工具
* **DALI / TM-align**：经典的高精度三维结构比对算法。
* **Foldseek**：新一代超高速结构比对工具，将三维局部结构离散化为“3Di 字母表”，实现比传统方法快数万倍的数据库检索。

---

### Module 4: AI Structure Prediction & Design（AI 结构预测与设计）— 20 min

#### 4.1 从同源建模到深度学习
* **Homology Modeling（同源建模）**：基于“序列相似则结构相似”的假设，寻找已知结构的同源蛋白作为 Template（模板）构建目标结构（代表工具：SWISS-MODEL, MODELLER）。
* **Deep Learning Prediction（深度学习预测）**：**AlphaFold2 / AlphaFold3** 与 **ESMFold**。
  * **MSA (Multiple Sequence Alignment，多序列比对)**：AlphaFold2 通过检索海量同源序列，利用共进化（Co-evolution）信息推断残基间的空间距离矩阵（Distogram）。
  * **Evoformer & Structure Module**：核心神经网络架构，直接输出三维原子坐标。
  * **AlphaFold3**：引入扩散模型（Diffusion Model），不仅能预测单体，还能精准预测蛋白质与 DNA、RNA、小分子配体（Ligand）及离子的复合物结构。

#### 4.2 预测结构的质量评估指标（必看）
拿到 AlphaFold 预测结果时，必须检查以下两个指标：
1. **pLDDT (predicted Local Distance Difference Test，预测局部距离差异测试)**：
   * 范围 0 - 100，评估**单个残基局部结构**的置信度（在输出 PDB 文件中通常保存在 B-factor 列中）。
   * **> 90**（深蓝）：极高置信度，侧链构象通常也很准确。
   * **70 - 90**（浅蓝）：置信度良好，主链骨架可靠。
   * **50 - 70**（黄色）：低置信度，需谨慎使用。
   * **< 50**（橙色）：极低置信度，通常对应 **IDR (Intrinsically Disordered Region，固有无序区)**，即在生理状态下本身就不具备固定三维结构的柔性区域。
2. **PAE (Predicted Aligned Error，预测对齐误差)**：
   * 一个二维热图（Heatmap），表示当以残基 x 对齐时，残基 y 的预期位置误差（单位：Å）。
   * **用途**：判断不同结构域（Domain）之间或复合物不同亚基之间的**相对位置是否可靠**。如果两个结构域之间的 PAE 区域呈深绿色（误差低），说明它们的相对空间排布可信；若呈白色/浅色（误差高），说明两个结构域之间由柔性连接子相连，相对位置不固定。

#### 4.3 蛋白质设计（Protein Design）前沿概览
* **Inverse Folding（逆向折叠 / 序列设计）**：给定目标三维骨架，预测能够折叠成该形状的氨基酸序列（代表工具：**ProteinMPNN**）。
* **De Novo Backbone Generation（从头骨架生成）**：利用扩散模型从零生成全新的蛋白质三维骨架（代表工具：**RFdiffusion**）。

---

## 第二部分：高级生信进阶与阿尔茨海默病（AD）结构信息学专题

### 1. 认知迁移：从 DNA/RNA 组学到三维结构信息学

在 DNA/RNA 组学中，核心处理一维序列（1D Sequence）和表达矩阵；在结构维度，核心是将一维特征投射到三维坐标（3D Coordinates）：

| DNA / RNA 组学维度 | 蛋白质结构信息学映射（3D Mapping） | 核心分析工具与指标 |
| :--- | :--- | :--- |
| **Missense Variant (错义突变 / GWAS SNP)** | **Mutational Impact on Stability & Binding**（突变对折叠稳定性与结合亲和力的影响） | FoldX, Rosetta, **AlphaMissense** ($\Delta\Delta G$, 吉布斯自由能变) |
| **Alternative Splicing (可变剪接 / Isoform)** | **Domain Loss & Structural Remodeling**（结构域缺失与构象重塑） | AlphaFold3, **Foldseek** (比较不同 Isoform 的结构拓扑差异) |
| **Co-expression Network (共表达网络 / PPI)** | **Physical Interface & Complex Assembly**（物理相互作用界面与复合物组装） | AlphaFold-Multimer / AF3, **PAE (预测对齐误差)**, ipTM |
| **Differential Expression (差异表达靶点)** | **Druggability & Pocket Identification**（成药性与变构/正构结合口袋识别） | fpocket, SiteMap, **DiffDock** (分子对接) |

---

### 2. 实战代码管线：批量结构解析、突变映射与 AD 靶点筛选（Python）

现代高通量结构解析推荐使用 C++ 底层加速的 **`gemmi`** 或 **`biotite`** 处理大规模 `.cif` 文件。

#### 实战场景：评估 AD 风险基因（如 *TREM2*）错义突变的空间位置与置信度

```python
import gemmi
import numpy as np

def analyze_ad_target_structure(cif_path: str, risk_variant_resnum: int, chain_id: str = "A"):
    """
    解析 AlphaFold 预测的 mmCIF 结构，提取 AD 风险突变位点的空间坐标与 pLDDT 置信度，
    并计算其 8 Å 空间微环境（Microenvironment）内的邻近残基。
    """
    # 1. 使用 gemmi 高速读取 mmCIF 文件
    structure = gemmi.read_structure(cif_path)
    model = structure[0]
    chain = model[chain_id]

    target_ca = None
    target_plddt = None
    all_ca_atoms = []

    # 2. 遍历残基提取 C-alpha 坐标及 pLDDT (存储在 B-factor 字段)
    for res in chain:
        if "CA" in res:
            ca_atom = res["CA"][0]
            all_ca_atoms.append((res.seqid.num, res.name, ca_atom.pos, ca_atom.b_iso))
            if res.seqid.num == risk_variant_resnum:
                target_ca = ca_atom.pos
                target_plddt = ca_atom.b_iso

    if target_ca is None:
        raise ValueError(f"Residue {risk_variant_resnum} not found in chain {chain_id}")

    # 3. 空间邻近搜索：寻找 3D 距离在 8.0 Å 以内的接触残基（一维序列上可能相距很远）
    neighbors = []
    for resnum, resname, pos, plddt in all_ca_atoms:
        if resnum != risk_variant_resnum:
            dist = target_ca.dist(pos)
            if dist <= 8.0:
                neighbors.append((resnum, resname, round(dist, 2), round(plddt, 1)))

    return {
        "variant_resnum": risk_variant_resnum,
        "pLDDT": round(target_plddt, 2),
        "3D_neighbors_within_8A": sorted(neighbors, key=lambda x: x[2])
    }

# 示例调用：分析 TREM2 经典 AD 风险突变位点 R47H (第 47 位精氨酸)
# 需预先从 AFDB 下载 AF-Q9NZC2-F1-model_v4.cif
# result = analyze_ad_target_structure("AF-Q9NZC2-F1-model_v4.cif", 47)
# print(result)
```

---

### 3. Alzheimer's Disease (AD) 结构信息学深度专题

AD 的核心病理特征是**蛋白质错误折叠（Protein Misfolding）**与**淀粉样纤维化（Amyloid Fibrillization）**。

#### AD 四大核心结构靶点与分析切入点

1. **Amyloid-β (Aβ40 / Aβ42，β-淀粉样蛋白)**
   * **结构特征**：天然状态下为 **IDR（固有无序区）**，但在病理条件下聚集形成富含 **Cross-β Sheet（交叉 β-折叠）** 的原纤维（Fibril）。
   * **结构信息学策略**：常规单体折叠预测对其意义有限，需重点关注 **Cryo-EM（冷冻电镜）解析的纤维多态性（Polymorphs）**（如 PDB ID: `7Q4B` 揭示的不同 AD 亚型脑组织中的 Aβ42 纤维结构）。
2. **Tau Protein（Tau 蛋白 / MAPT）**
   * **结构特征**：微管相关蛋白，发生过度磷酸化（Hyperphosphorylation）后脱离微管，形成 **PHF（Paired Helical Filaments，成对螺旋丝）** 和 **SF（Straight Filaments，直丝）**。
   * **结构信息学策略**：研究不同 Tauopathy（Tau 蛋白病，如 AD vs. Pick's disease）中 Tau 核心折叠区域的 **Fold 差异**，以及磷酸化位点对局部静电势（Electrostatic Potential）的改变。
3. **TREM2（髓系细胞触发受体 2）与 APOE4**
   * **结构特征**：AD 遗传学中最强效的风险因子。例如 **TREM2 R47H** 突变位于免疫球蛋白样结构域（Ig-like domain）的表面配体结合区，破坏了其与磷脂及 Aβ 寡聚体的静电结合界面。
   * **结构信息学策略**：利用 **AlphaFold3** 建模 `TREM2 - Ligand` 或 `APOE4 - Lipid` 复合物，结合 **MD（Molecular Dynamics，分子动力学模拟）** 评估突变导致的结合自由能变化（$\Delta\Delta G$）。
4. **γ-Secretase（γ-分泌酶复合物）**
   * **结构特征**：跨膜四亚基蛋白酶复合物（包含 Presenilin-1, PSEN1），负责切割 APP（淀粉样前体蛋白）产生 Aβ。家族性 AD（FAD）中大量错义突变集中在 PSEN1 跨膜螺旋上。
   * **结构信息学策略**：分析 FAD 突变如何改变底物结合通道的构象开放度，导致切割位点偏移（产生更易聚集的 Aβ42 而非 Aβ40）。

---

### 4. 进阶工作流：分子对接与蛋白质从头设计

#### 4.1 方向 A：小分子筛选与分子对接（Molecular Docking）
适用于靶向酶活性口袋（如 BACE1、GSK3β）或寻找结合 Tau 纤维的 PET 显像剂：
1. **口袋识别（Pocket Detection）**：使用 `fpocket` 扫描目标结构表面，计算口袋体积、疏水性及 **Druggability Score（成药性评分）**。
2. **基于深度学习的盲对接（Blind Docking）**：使用 **DiffDock** 或 **AutoDock Vina**，将 FDA 获批药物库（如 DrugBank）或天然产物库与 AD 靶点进行高通量对接，根据 **Binding Affinity（结合亲和力，kcal/mol）** 和扩散置信度排序。
3. **相互作用指纹分析（PLIP）**：使用 `PLIP (Protein-Ligand Interaction Profiler)` 自动提取氢键、π-π 堆积（Pi-Stacking）及疏水接触，验证关键残基是否被锁定。

#### 4.2 方向 B：蛋白质从头设计（De Novo Protein Design）
适用于设计高亲和力 **Mini-binder（微型结合蛋白）** 或 **纳米抗体（Nanobody）**，用于中和 Aβ 寡聚体或激活小胶质细胞上的 TREM2：

```text
[目标靶点结构 (如 TREM2 胞外域)] 
       │
       ▼  1. 指定结合热点残基 (Hotspot Residues)
[RFdiffusion (扩散模型骨架生成)] ──► 生成 1,000+ 个互补的 Binder 空间骨架 (.pdb)
       │
       ▼  2. 逆向折叠 (Inverse Folding)
[ProteinMPNN] ────────────────────► 为每个骨架设计 8-16 条最优氨基酸序列 (.fasta)
       │
       ▼  3. 计算机虚拟验证 (In Silico Validation)
[AlphaFold3 / ColabFold] ─────────► 重新预测 Binder-Target 复合物结构
       │
       ▼  4. 严苛过滤阈值 (Filtering)
筛选指标: ipTM > 0.80, pAE_interaction < 5.0 Å, Binder pLDDT > 90 ──► 送入湿实验合成验证
```

---

### 5. 实战项目规划（简历/作品集级）

* **课题名称**：*Structural & Energetic Landscape of AD-Associated Rare Variants in Microglial Receptors (TREM2 / PLCG2 / ABI3)*（小胶质细胞受体中 AD 罕见突变的三维结构与能量图谱分析）。
* **核心步骤**：
  1. 从 gnomAD 和 AD GWAS 数据库提取目标基因的错义突变（区分致病突变与良性多态性）。
  2. 获取 AF3 预测的受体与下游信号配体复合物结构。
  3. 批量运行 **FoldX** 计算所有突变的折叠自由能变（$\Delta\Delta G_{\text{fold}}$）和结合自由能变（$\Delta\Delta G_{\text{bind}}$），并结合 **AlphaMissense** 评分绘制三维结构热图（使用 ChimeraX 渲染）。

---

*This is for informational purposes only. For medical advice or diagnosis, consult a professional. AI responses may include mistakes.*
