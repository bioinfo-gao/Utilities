# Protein Structure Informatics：面向高级生物信息学家的系统教程

**中文讲解 · English terminology 为主 · 约 60 分钟 · Alzheimer's
Disease（AD，阿尔茨海默病）重点应用**

本教程面向具有丰富 genomics、transcriptomics、RNA/DNA bioinformatics
项目经验，但尚未系统从事 protein informatics 的高级研究人员。

核心目标：从 Nucleotide Sequence Informatics 过渡到 Protein Structure
Informatics，并能够理解、分析和开展 AD 相关蛋白质结构研究。

已有经验可以迁移到： - Sequence alignment、variant
analysis、annotation、motif discovery - Multi-omics integration：从 gene
expression 到 protein abundance，再到 protein structure - Statistical
analysis、machine learning、clustering、dimensionality reduction -
Pipeline development、reproducibility、large-scale data processing

真正需要补上的知识层次： 1. **Protein structural
biology**：蛋白质三维结构及其生物学意义。 2. **Structural
bioinformatics**：结构数据、计算分析、结构比较及预测。 3.
**Disease-oriented structural
informatics**：把结构变化与疾病机制、药物靶点联系起来。

------------------------------------------------------------------------

## 课程安排：60 分钟

  --------------------------------------------------------------------------------------------
  时间                    主题                    内容
  ----------------------- ----------------------- --------------------------------------------
  00--08 min              Protein structure       结构层次、氨基酸、折叠与构象
                          fundamentals            

  08--18 min              Structural data &       PDB、UniProt、AlphaFold DB、结构文件
                          databases               

  18--30 min              Computational           Structure
                          structural analysis     alignment、domains、motifs、binding
                                                  pockets、RMSD

  30--40 min              AI-based structure      AlphaFold、confidence、complex
                          prediction              prediction、limitations

  40--55 min              Alzheimer's disease     Aβ、Tau、APP、secretases、APOE、结构与疾病
                          applications            

  55--60 min              Research workflow &     建立可复用的结构生物信息学分析 pipeline
                          hands-on project        
  --------------------------------------------------------------------------------------------

# Part 1. Protein Structure Fundamentals（8 分钟）

## 1.1 从 DNA/RNA 到 Protein

中心法则：

`DNA → RNA → Protein`

DNA/RNA Informatics 主要研究 nucleotide sequence、gene
expression、transcription、splicing、regulatory elements。

Protein Informatics 还必须研究： - Amino acid sequence（氨基酸序列） -
Protein folding（蛋白质折叠） - Three-dimensional
conformation（三维构象） - Protein-protein
interaction，PPI（蛋白质相互作用） - Protein-ligand
interaction（蛋白质与小分子配体相互作用） - Post-translational
modification，PTM（翻译后修饰）

一个基因的表达量增加，并不必然意味着对应蛋白质的功能增强。原因包括
translation efficiency、protein degradation、protein
localization、PTM、protein conformational changes 和 protein
aggregation。

这对 AD 尤其重要：Tau 的病理性变化不能简单通过 MAPT mRNA expression
解释。

## 1.2 Four Levels of Protein Structure

  Level   英文术语               中文       核心概念
  ------- ---------------------- ---------- -------------------------------
  1       Primary structure      一级结构   Amino acid sequence
  2       Secondary structure    二级结构   α-helix、β-sheet、turn
  3       Tertiary structure     三级结构   单条 polypeptide 的整体折叠
  4       Quaternary structure   四级结构   多条 polypeptide 组成的复合体

重要概念：**Sequence determines structural possibilities, but biological
structure is not always a single static conformation.**

同一蛋白质可能有： - Multiple conformational states（多种构象状态） -
Intrinsically disordered regions，IDRs（内在无序区域） - Oligomeric
states（寡聚状态） - Aggregated states（聚集状态）

Tau 是研究这一概念的绝佳案例。

## 1.3 Amino Acids and Chemical Interactions

  类型                 Amino acids               结构分析意义
  -------------------- ------------------------- ------------------------------------
  Hydrophobic          Ala, Val, Leu, Ile, Met   Hydrophobic core
  Aromatic             Phe, Tyr, Trp             π--π interactions
  Positively charged   Lys, Arg, His             Electrostatic interactions
  Negatively charged   Asp, Glu                  Salt bridges
  Polar                Ser, Thr, Asn, Gln        Hydrogen bonding
  Special              Gly, Pro, Cys             Flexibility、turn、disulfide bonds

主要相互作用： 1. Hydrogen bonds（氢键） 2. Hydrophobic
interactions（疏水作用） 3. Electrostatic interactions（静电作用） 4.
Van der Waals forces（范德华力） 5. Disulfide bonds（二硫键） 6. π--π
interactions（芳香环堆积作用）

AD 中尤其值得关注 Hydrogen bonding 和 β-sheet formation。Aβ 和 Tau
的病理性 aggregation 都涉及高度有序的 β-sheet-rich amyloid structures。

## 1.4 Amyloid Structure

Amyloid
并不是简单的蛋白质沉淀，而是一种具有特定分子结构的蛋白质聚集状态，典型特征包括： -
Cross-β architecture（交叉 β 结构） - Repetitive β-strand organization -
Highly ordered fibrillar assembly - Often high structural stability

需要区分： - Monomer：单体 - Oligomer：寡聚体 - Protofibril：原纤维 -
Fibril：纤维

它们可能具有不同构象、不同毒性和不同生物学活性，并非只是按大小排列的同一种状态。

# Part 2. Structural Data and Databases（10 分钟）

## 2.1 Protein Data Bank（PDB）

[RCSB Protein Data Bank](https://www.rcsb.org/) 是 Protein Structure
Informatics 最重要的基础数据库之一，主要收录 experimentally determined
structures： - X-ray crystallography（X 射线晶体学） - Cryo-electron
microscopy，Cryo-EM（冷冻电镜） - Nuclear magnetic
resonance，NMR（核磁共振）

PDB 是实验结构数据库，不等于所有蛋白质的理论结构数据库。

一个 PDB structure entry 通常包含： - Atomic coordinates - Protein
chains - Amino acid residues - Ligands - Metal ions - Experimental
metadata - Resolution and validation information

一个 Cryo-EM
结构可能包含完整的多蛋白复合体，而不只是一个蛋白质。这对研究 γ-secretase
非常重要。

## 2.2 AlphaFold Protein Structure Database

[AlphaFold Protein Structure Database](https://alphafold.ebi.ac.uk/)
提供 AI-predicted protein
structures。它让许多过去缺少实验结构的蛋白质拥有了可供研究的计算模型。

需要掌握的指标：

**pLDDT --- predicted Local Distance Difference Test**

表示局部结构预测可信度。

  pLDDT      一般解释
  ---------- ----------------------
  90--100    Very high confidence
  70--90     Confident
  50--70     Low confidence
  Below 50   Very low confidence

pLDDT 不是实验结构的真实精度，也不是蛋白质功能评分。

**PAE --- Predicted Aligned Error**

用于评估不同 residues 或 domains 之间相对位置的不确定性。例如，两个
domain 各自 pLDDT 很高，但它们之间的相对位置 PAE 很高，说明 domain
内部结构可能可靠，但整体排列未必可靠。

## 2.3 UniProt：连接 Sequence 和 Structure

[UniProt](https://www.uniprot.org/) 是从 sequence informatics 过渡到
Protein Informatics 的重要桥梁。可以从 protein accession 获取： -
Protein sequence - Gene name - Protein function - Domains - Active
sites - PTM annotations - Disease associations - PDB cross-references -
AlphaFold structure links

AD 相关蛋白：

  Gene    Protein                              UniProt accession
  ------- ------------------------------------ -------------------
  APP     Amyloid precursor protein            P05067
  MAPT    Microtubule-associated protein tau   P10636
  APOE    Apolipoprotein E                     P02649
  BACE1   Beta-secretase 1                     P56817
  PSEN1   Presenilin-1                         P49768

这些 accession 可以用于建立后续结构分析 pipeline。

## 2.4 其他重要数据库

  ----------------------------------------------------------------------------------------------------
  Database                                                         主要用途
  ---------------------------------------------------------------- -----------------------------------
  [PDBe](https://www.ebi.ac.uk/pdbe/)                              欧洲 PDB 数据及分析

  [InterPro](https://www.ebi.ac.uk/interpro/)                      Protein domains and families

  [HMMER](https://www.ebi.ac.uk/Tools/hmmer/)                      Protein sequence/domain search

  [PDBsum](https://www.ebi.ac.uk/thornton-srv/databases/pdbsum/)   Protein structure interaction
                                                                   summaries

  [ChEMBL](https://www.ebi.ac.uk/chembl/)                          Bioactive compounds and drug-target
                                                                   data

  [AlphaFold DB](https://alphafold.ebi.ac.uk/)                     Predicted structures
  ----------------------------------------------------------------------------------------------------

推荐建立数据关系：

`Gene → Transcript → Protein → Domain → Structure`

## 2.5 Structure File Formats

  Format       用途
  ------------ --------------------------------
  PDB          传统蛋白质坐标格式
  mmCIF        现代、信息更完整的结构数据格式
  PDBx/mmCIF   PDB 采用的标准结构数据表达体系

典型 PDB 文件记录包括：

``` text
HEADER
TITLE
COMPND
SOURCE
REMARK
ATOM
HETATM
TER
END
```

-   `ATOM`：蛋白质等标准聚合物原子的坐标。
-   `HETATM`：Ligands、ions 和其他非标准组分。
-   `REMARK`：实验及结构相关说明。

一个原子的基本信息可表示为：

`Atom = (x, y, z, element, residue, chain)`

Protein Structure Analysis 的关键数据不只是序列，还包括每一个 atom
在三维空间中的坐标。

# Part 3. Computational Structural Analysis（12 分钟）

## 3.1 Sequence Alignment vs Structure Alignment

-   Sequence alignment：比较 amino acid sequence。
-   Structure alignment：比较三维空间中的结构。

两个蛋白质的 sequence identity 可能很低，但 3D structure
仍然相似。反过来，sequence identity
较高，也不保证在特定条件下具有相同构象。

常用工具：

  Tool       用途
  ---------- ---------------------------------
  TM-align   Protein structure alignment
  US-align   Protein、RNA 等结构对齐
  Foldseek   大规模 protein structure search
  DALI       Structure similarity search
  PyMOL      结构可视化与比较

**RMSD --- Root Mean Square Deviation**

结构对齐后对应原子坐标的均方根偏差：

\[ RMSD=`\sqrt{\frac{1}{N}\sum_{i=1}^{N}\left\|x_i-y_i\right\|^2}`{=tex}
\]

RMSD 越低通常表示匹配原子之间的几何差异越小。但 RMSD 高度依赖
alignment、原子选择和结构区域，不能单独作为整体结构相似性的判据。

**TM-score --- Template Modeling score**

衡量两个蛋白质整体拓扑结构相似程度的指标，通常比单纯 RMSD
更适合不同长度蛋白质之间的结构比较。

**Sequence Identity**

氨基酸序列中完全一致的位置所占比例。

三者不能互相替代。

## 3.2 Protein Domains and Motifs

一个 protein 不一定是单一的完整折叠结构，可能由多个功能区域组成： -
Protein domain（结构域） - Active site（活性位点） - Binding
site（结合位点） - Transmembrane domain（跨膜结构域） - Signal
peptide（信号肽） - Disordered region（无序区域）

常用工具和数据库： - InterPro - Pfam - SMART - CATH - SCOP

**Domain architecture** 是重要概念。两个蛋白质可能含有相似 domain，但
domain 排列顺序、连接方式和相互作用不同，因此功能可能不同。这在
APP、Presenilin 等膜蛋白研究中尤其有用。

## 3.3 Protein Interaction Analysis

研究 AD 不能只研究单个 protein，还必须考虑 protein-protein interaction
network。

简化的 APP processing 路径：

``` text
APP
 ├── α-secretase pathway → non-amyloidogenic processing
 └── BACE1 → β-CTF/C99 → γ-secretase → Aβ40 / Aβ42
                                            ↓
                                    oligomers / fibrils
```

另一条重要病理轴：

``` text
MAPT / Tau → abnormal modification and conformational change
           → Tau aggregation → PHF / SF
```

结构分析可以研究： - Binding interface - Interaction residues - Hydrogen
bond networks - Electrostatic complementarity - Binding affinity -
Protein conformational changes

常用工具：

  Tool       功能
  ---------- ------------------------------------------
  PyMOL      结构可视化
  ChimeraX   大型分子复合体可视化
  PDBePISA   Protein interfaces
  HADDOCK    Protein-protein docking
  HDOCK      Protein-ligand / protein-protein docking
  PRODIGY    Binding affinity estimation

## 3.4 Binding Pocket and Molecular Docking

需要掌握： - Binding pocket（结合口袋） - Ligand（配体） - Docking
score（对接评分） - Binding affinity（结合亲和力） - Hydrogen
bond（氢键） - Hydrophobic contact（疏水接触）

典型研究问题：某个 mutation 是否改变药物结合口袋？

分析流程： 1. 获取 WT protein structure。 2. 获取 mutant sequence。 3.
建立 mutant structural model。 4. 比较 WT 和 mutant 的结构。 5. 识别
binding pocket 的变化。 6. 对比 ligand docking poses。 7.
通过实验或更严格的计算方法验证。

Docking score 不等于真实 binding affinity，也不能单独证明某种药物有效。

## 3.5 Structural Analysis Tools

推荐初始技术栈：

-   [PyMOL](https://pymol.org/)：Structure
    visualization、alignment、selection、rendering。
-   [UCSF ChimeraX](https://www.cgl.ucsf.edu/chimerax/)：Large
    complexes、Cryo-EM maps、molecular visualization。
-   [Biopython](https://biopython.org/)：Structure parsing、sequence
    processing、bioinformatics pipelines。
-   [Foldseek](https://search.foldseek.com/)：Large-scale structural
    similarity search。

# Part 4. AI-Based Protein Structure Prediction（10 分钟）

## 4.1 AlphaFold：为什么它改变了 Protein Informatics？

传统实验结构研究可能需要 protein purification、crystallization、X-ray
diffraction 或 Cryo-EM reconstruction。AlphaFold 让很多情况下仅凭
protein sequence 就可以获得结构预测模型。

但必须明确：

**AlphaFold prediction ≠ experimentally validated structure。**

## 4.2 AlphaFold2 vs AlphaFold3

  Feature             AlphaFold2             AlphaFold3
  ------------------- ---------------------- ----------------------
  Protein monomer     Excellent capability   Excellent capability
  Protein complexes   Supported              Improved
  Protein-DNA         相对有限               Supported
  Protein-RNA         相对有限               Supported
  Small molecules     Limited                Supported
  PTM and ions        Limited                Improved

AlphaFold3 将预测对象扩展到更广泛的 biomolecular complexes，包括蛋白质与
DNA、RNA、ligands 等分子的相互作用结构。

资源： - [AlphaFold
research](https://deepmind.google/science/alphafold/) - [AlphaFold3
GitHub](https://github.com/google-deepmind/alphafold3)

## 4.3 一个重要限制：Intrinsic Disorder

Tau 是 intrinsically disordered
protein（IDP，内在无序蛋白）。它在生理状态下不像许多 globular proteins
那样具有稳定的单一三级结构。

Tau 结构会受到以下因素影响： - Phosphorylation - Acetylation - Protein
binding - Microtubule association - Aggregation - Cellular environment

因此，不能简单地把 AlphaFold 给出的 MAPT 全长预测模型，当作 AD
患者脑组织中 Tau 的真实病理结构。

对于 Tau，应优先研究： 1. Experimentally determined Tau structures。 2.
Patient-derived Tau fibrils。 3. Cryo-EM atomic models。 4.
PTM-associated conformational changes。 5. Different Tau isoforms and
fibril polymorphs。

## 4.4 Structure Prediction Quality Control

成熟的分析 pipeline 至少应检查： - pLDDT - PAE - Ramachandran plot -
Clash score - Side-chain rotamers - Missing residues - Structural
coverage - Biological assembly

常用工具：MolProbity、PDB-REDO、DSSP、ProCheck。

局部结构质量很高的预测，并不代表蛋白质复合体的生物学构象正确。

# Part 5. Alzheimer's Disease Structural Informatics（15 分钟）

这是整门课程最重要的应用部分。AD 不应仅仅看成 Amyloid-β
disease；它是一个多蛋白、多构象、多尺度研究体系。

重点研究对象： 1. APP processing and Aβ generation 2. Aβ aggregation and
amyloid fibrils 3. Tau misfolding and aggregation 4. APOE structure and
lipid interactions 5. γ-secretase complex 6. Protein interactions and
therapeutic targets

## 5.1 AD 的主要结构生物学研究对象

  -----------------------------------------------------------------------
  Gene                    Protein                 主要研究问题
  ----------------------- ----------------------- -----------------------
  APP                     Amyloid precursor       Aβ 的来源
                          protein                 

  BACE1                   Beta-secretase 1        APP 的 β-cleavage

  PSEN1                   Presenilin 1            γ-secretase 催化核心

  PSEN2                   Presenilin 2            γ-secretase 组成部分

  MAPT                    Tau                     Neurofibrillary tangles

  APOE                    Apolipoprotein E        Lipid transport、Aβ
                                                  clearance

  TREM2                   Triggering receptor     Microglial signaling
                          expressed on myeloid    
                          cells 2                 

  LRP1                    LDL receptor-related    Aβ transport and
                          protein 1               clearance

  CD33                    CD33 antigen            Microglial immune
                                                  regulation
  -----------------------------------------------------------------------

有些蛋白质直接参与 Aβ 产生，有些参与 Aβ 清除，有些影响 Tau
aggregation，还有些通过 microglia、lipid metabolism、immune signaling
影响 AD。

## 5.2 Amyloid Precursor Protein（APP）

-   Gene: APP
-   UniProt: [P05067](https://www.uniprot.org/uniprotkb/P05067/entry)

APP 是一种 transmembrane protein（跨膜蛋白），包含： - Extracellular
domain - Transmembrane domain - Intracellular cytoplasmic tail

APP 是 Aβ 的前体，具有两条主要加工路径。

**Non-amyloidogenic pathway（非淀粉样途径）**

``` text
APP → α-secretase → α-CTF → γ-secretase → p3 + AICD
```

**Amyloidogenic pathway（淀粉样途径）**

``` text
APP → BACE1 (β-secretase) → β-CTF / C99
    → γ-secretase → Aβ40 / Aβ42 + AICD
```

Aβ42 比 Aβ40 更容易形成聚集体，这与其更强的 aggregation propensity
有关。

APP 结构研究方向：

**A. Mutation analysis** - Cleavage sites - Protein folding - Protein
trafficking - Aβ production - Aβ42/Aβ40 ratio

**B. Structural domain analysis**

研究 APP 不同 extracellular domains 的结构和功能。

**C. Protein-protein interactions**

研究 APP 与 secretases、其他膜蛋白及受体之间的相互作用。

APP 是膜蛋白，不能直接把全长蛋白的 AlphaFold
预测结构理解成细胞膜中的真实构象。

## 5.3 BACE1：β-secretase

-   UniProt: [P56817](https://www.uniprot.org/uniprotkb/P56817/entry)

BACE1 是 aspartic protease（天冬氨酸蛋白酶），催化 APP 的 β-site
cleavage。

结构研究重点： - Catalytic domain - Active site - Aspartic acid
catalytic residues - Substrate recognition - Inhibitor binding

典型 structure-based drug discovery 问题： 1. Inhibitor 结合在哪个位置？
2. 哪些 amino acid residues 参与结合？ 3. 是否形成 hydrogen bonds？ 4.
是否存在 hydrophobic interactions？ 5. Mutation 是否影响 ligand
binding？ 6. 不同 inhibitor 的 binding poses 有什么区别？

AD 药物研发方面的教训：BACE1 抑制剂虽然在分子机制上能够降低 Aβ
产生，但多个临床开发项目未能获得预期临床获益，并出现安全性或认知方面的问题。结构上能够有效抑制一个靶点，不等于能够改善患者的疾病结局。

## 5.4 γ-secretase：多蛋白复合体

γ-secretase 不是单独一种蛋白质，而是一个 membrane protein
complex。主要由四个组成部分构成：

  Component           Function
  ------------------- --------------------------------------------
  PSEN1 / PSEN2       Catalytic subunit
  Nicastrin (NCSTN)   Substrate recognition and regulation
  APH1                Complex stabilization
  PEN2                Presenilin maturation and complex function

Presenilin 是催化核心。γ-secretase 对 APP C99 进行 successive
intramembrane cleavage，产生不同长度的 Aβ peptides。

研究重点： - Complex assembly - Membrane topology - Catalytic
mechanism - Substrate binding - Processivity - Aβ40/Aβ42 production
ratio

AD-related PSEN1 mutations 不一定只是降低 γ-secretase 活性，也可能改变
cleavage pattern 和 processivity。

可建立分析链：

`PSEN1 variant → amino acid change → structural change → enzyme function → Aβ profile`

这把 genomic variant analysis 与 structural biology 联系起来。

## 5.5 Amyloid-β（Aβ）：从 peptide sequence 到 amyloid fibril

主要研究对象： - Aβ40 - Aβ42 - Aβ oligomers - Aβ protofibrils - Aβ
fibrils

Aβ 单体的结构研究与 Aβ fibril 的结构研究是两个不同层次的问题。Aβ42
不一定具有一个稳定、唯一的 globular structure；发生 aggregation
后，会形成有序的 cross-β architecture。

结构研究重点：

1.  **Aggregation-prone regions**：哪些 amino acid regions 促进
    aggregation。
2.  **β-sheet organization**：不同 β-strands 如何排列。
3.  **Fibril polymorphism**：相同 peptide sequence 可以形成不同 fibril
    structures。
4.  **Oligomer structure**：研究 oligomer 构象与潜在毒性的联系。
5.  **Seeding**：研究已有 fibrils 如何促进新的 Aβ aggregation。

一个重要研究原则：**In vitro structure 与 patient-derived structure
必须严格区分。** 人体脑组织中的 Aβ fibrils 存在不同 structural
conformers，不能简单地用体外合成 Aβ fibrils 的结构代替。

## 5.6 Tau / MAPT：重要的 AD 结构研究方向

-   Gene: MAPT
-   UniProt: [P10636](https://www.uniprot.org/uniprotkb/P10636/entry)

Tau 是 AD 重要的 intracellular pathological protein。正常情况下，Tau 与
microtubules 结合，参与微管稳定和细胞内运输。在 AD 中，Tau
出现异常修饰、构象改变和 aggregation，形成 neurofibrillary tangles。

### Tau 的特殊性

Tau 是 intrinsically disordered protein。它具有多个
isoforms，主要涉及： - 3R Tau - 4R Tau

两者区别在于 microtubule-binding repeat regions 的数量。人脑中的主要 Tau
isoforms 包括 3R 和 4R，不同 isoform 的比例与疾病背景有关。

### Tau 的主要结构术语

  Term               中文                      意义
  ------------------ ------------------------- --------------------------
  PHF                Paired helical filament   配对螺旋丝
  SF                 Straight filament         直丝
  Protofilament      原丝                      Fibril 的基本组成单元
  Tau fibril         Tau 纤维                  聚集形成的纤维状结构
  Tau seeding        Tau 种子传播              促进其他 Tau 聚集的过程
  Tau polymorphism   Tau 构象多态性            同一蛋白形成不同纤维结构

2017 年 Nature 发表的研究，通过 Cryo-EM 获得了 AD 患者脑组织来源的 Tau
PHF 和 SF 高分辨率结构。PHF 和 SF 具有相似的基本 protofilament
fold，但两种结构的 protofilament packing 不同。Tau
的核心结构区域主要位于 residues 306--378（具体编号取决于采用的 Tau
isoform）。

### 为什么 Tau 结构值得深入研究？

**第一：Structural polymorphism**

相同 Tau sequence 可以形成不同的 amyloid conformations。

**第二：Disease specificity**

AD、CTE、CBD、Pick's disease 等 tauopathies 可能具有不同的 Tau fibril
folds。

**第三：PTM-dependent structural changes**

Phosphorylation、acetylation 等修饰可能影响 Tau 的相互作用、构象和
aggregation。

2024 年的 time-resolved Cryo-EM 研究进一步揭示 Tau fibril assembly
的中间结构状态，说明聚集过程不是简单的 monomer 直接转化为成熟 fibril。

### Tau PET ligand

2024 年 Nature Communications 研究解析了 AD 患者来源 Tau PHF 与 PET
ligand MK-6240 的复合结构，获得 2.31 Å 分辨率结构，并发现 ligand 与 Tau
PHF 内部特定结合位点相互作用。涉及的 Tau residues 包括
Gln351、Lys353、Ile360。

这说明结构生物信息学不仅可以研究 Tau
如何聚集，还可以研究影像诊断分子如何识别特定 Tau fibril conformations。

论文：[Cryo-EM structure of Alzheimer's disease tau filaments with PET
ligand MK-6240
(2024)](https://www.nature.com/articles/s41467-024-52265-x)

## 5.7 APOE：连接 Genetics、Protein Structure 和 AD Risk

-   UniProt: [P02649](https://www.uniprot.org/uniprotkb/P02649/entry)

APOE 有三个主要常见等位型：

  Isoform   关键氨基酸差异
  --------- -----------------
  APOE2     Cys112 / Cys158
  APOE3     Cys112 / Arg158
  APOE4     Arg112 / Arg158

这里的编号采用成熟蛋白的常见命名方式；若使用 UniProt precursor
numbering，需要注意信号肽造成的编号差异。

APOE4 是 late-onset AD 的重要遗传风险因素。

值得研究： - APOE2、APOE3、APOE4 的结构差异 - Lipid binding -
Lipoprotein particle formation - APOE 与 Aβ 的相互作用 - APOE 与 LDL
receptor family 的相互作用 - APOE4 相关的 conformational stability -
APOE4 与 microglial function 的关系

APOE 具有 N-terminal domain 和 C-terminal domain。不同 isoforms
的氨基酸差异可能影响两个区域之间的相互作用及整体构象。因此，APOE4
研究不能只比较两个突变位点周围的局部结构，还应研究 domain-level
conformational changes。

分析链：

`Genotype → Protein isoform → Structural difference → Molecular interaction → AD risk`

APOE4 与 AD risk
的关联不能简单归结为一个静态结构变化。Lipidation、细胞类型、蛋白质水平、代谢和环境都会影响其作用。

## 5.8 TREM2：连接 Protein Structure 和 Neuroinflammation

-   [UniProt TREM2](https://www.uniprot.org/uniprotkb/Q9NZC2/entry)

TREM2 是 microglial receptor，与以下过程有关： - Microglial activation -
Lipid sensing - Phagocytosis - Plaque-associated microglia -
Neuroinflammation

结构生物学可以研究： 1. TREM2 extracellular domain。 2. Ligand-binding
interfaces。 3. Disease-associated mutations。 4. Protein stability。 5.
Receptor-ligand interactions。

例如，可以研究 TREM2 R47H variant 如何影响 ligand interaction 和
receptor function。

这一方向适合将 GWAS、variant annotation、protein structure 和
single-cell RNA-seq 整合起来。

## 5.9 从离体结构到脑组织原位结构

推荐阅读 2024 年 Nature 论文：

[CryoET of β-amyloid and tau within postmortem Alzheimer's disease
brain](https://www.nature.com/articles/s41586-024-07680-x)

其方法包括： - Cryo-fluorescence microscopy - Cryo-FIB-SEM -
Cryo-electron tomography（CryoET） - Subtomogram averaging

它将结构分析从 purified fibrils 推进到 human brain tissue
的原位环境。研究显示，Aβ plaques 中包含不同类型的 fibrils 和
protofilament-like structures；Tau filaments
在组织中的排列具有空间异质性。同一 cluster 内的 Tau filaments
相对相似，但不同 cluster 之间可以存在差异。

未来 AD Structural Informatics 不应只研究单一 PDB entry，而应逐步研究：

`Protein structure → Protein assembly → Cellular context → Tissue architecture`

这也是从传统 Structural Bioinformatics 走向 Integrative Structural
Biology 的重要方向。

# Part 6. Research Workflow：如何真正开展项目（5 分钟）

## 6.1 标准分析流程

1.  **Target identification**：Gene、Protein
    accession、Disease-associated variants。
2.  **Sequence retrieval**：UniProt、NCBI、Ensembl、FASTA。
3.  **Structure retrieval**：PDB、AlphaFold DB、ModelArchive。
4.  **Structure preparation**：Chain selection、residue mapping、missing
    residues、ligand preparation。
5.  **Structural analysis**：Alignment、RMSD、domains、binding
    pockets、interactions。
6.  **Variant analysis**：WT vs mutant、local structural
    changes、stability、functional hypotheses。
7.  **Biological interpretation**：AD pathways、PPI、protein
    aggregation、drug-target relevance。
8.  **Integration and reporting**：Genomics + Transcriptomics +
    Proteomics + Structural Informatics。

## 6.2 Python 环境

建议在 Linux / WSL 中建立独立环境：

``` bash
conda create -n protein_struct python=3.11
conda activate protein_struct

pip install biopython biotite \
    pandas numpy scipy \
    matplotlib seaborn \
    requests
```

外部软件另行安装： - PyMOL - ChimeraX - Foldseek - TM-align - DSSP -
FreeSASA - GROMACS（后续需要 Molecular Dynamics 时）

## 6.3 Python：读取 Protein Structure

``` python
from Bio.PDB import PDBParser
from Bio.SeqUtils import seq1

parser = PDBParser(QUIET=True)

structure = parser.get_structure(
    "tau",
    "tau_structure.pdb"
)

for model in structure:
    for chain in model:
        residues = [
            residue
            for residue in chain
            if residue.id[0] == " "
        ]

        sequence = "".join(
            seq1(res.resname, custom_map={"UNK": "X"})
            for res in residues
        )

        print("Chain:", chain.id)
        print("Length:", len(sequence))
        print("Sequence:", sequence)
```

这个例子完成： - PDB parsing - Chain identification - Residue
extraction - Protein sequence reconstruction

后续可以扩展为 residue-level annotation、structural alignment、distance
calculation、mutation mapping 和 protein interaction analysis。

## 6.4 Python：计算两个结构的 RMSD

``` python
from Bio.PDB import PDBParser
from Bio.PDB import Superimposer

parser = PDBParser(QUIET=True)

fixed = parser.get_structure("WT", "wt.pdb")
moving = parser.get_structure("MUT", "mutant.pdb")

fixed_atoms = []
moving_atoms = []

chain1 = fixed[0]["A"]
chain2 = moving[0]["A"]

for i in range(1, 100):
    try:
        fixed_atoms.append(chain1[i]["CA"])
        moving_atoms.append(chain2[i]["CA"])
    except KeyError:
        continue

sup = Superimposer()
sup.set_atoms(fixed_atoms, moving_atoms)

print("RMSD:", sup.rms)
```

注意：这只是概念演示。实际分析还需要先进行可靠的 sequence/structure
alignment，确保对应 residue 真正同源，处理 insertion、deletion 和
missing residues。不能简单假设两个结构的 residue numbering 一致。

## 6.5 推荐学习路线

  优先级   技术                  预期掌握目标
  -------- --------------------- ------------------------------------
  1        PyMOL                 能独立分析和展示蛋白质结构
  2        PDB / AlphaFold       能获取、评估和选择结构
  3        Biopython / Biotite   能建立结构数据处理 pipeline
  4        TM-align / Foldseek   能开展结构比较
  5        FreeSASA / DSSP       能分析结构特征
  6        Docking               能研究 protein-ligand interactions
  7        GROMACS               能进行 Molecular Dynamics

建议先不急于学习 Molecular
Dynamics。它的计算和理论成本较高，而且不是每个结构生物信息学项目都需要。

# Part 7. 建议实际开展的三个 AD 研究项目

## Project 1：APOE2 / APOE3 / APOE4 Structural Comparison

**研究问题**

APOE4 与 APOE3 的氨基酸差异，如何影响蛋白质构象、domain interaction 和
lipid binding？

**分析步骤** 1. 从 UniProt 获取 APOE sequence。 2. 获取
APOE2、APOE3、APOE4 相关结构模型及实验结构。 3. 建立 isoform-specific
models。 4. 比较结构差异。 5. 研究 surface electrostatics。 6. 分析
domain interaction。 7. 整合 AD GWAS 和 APOE-associated phenotypes。

**预期结果**

一个 APOE isoform structural comparison
pipeline，以及能够检验的分子机制假设。

难度：中等；建议 1--2 周。

## Project 2：Tau Fibril Structural Polymorphism

**研究问题**

为什么相同 Tau sequence 可以形成不同的 pathological fibril structures？

**分析步骤** 1. 收集 AD-derived Tau PHF、SF structures。 2. 收集其他
tauopathies 的 Tau structures。 3. 统一 residue numbering。 4. 使用
TM-align / US-align 比较。 5. 比较 β-sheet organization。 6. 分析 fibril
interfaces。 7. 比较 disease-specific structural features。

**预期结果**

Disease-specific Tau structural comparison database。

难度：中高；建议 2--4 周。

## Project 3：AD-associated Variant-to-Structure Analysis

**研究问题**

AD-associated genetic variants
是否通过改变蛋白质结构和分子相互作用影响疾病风险？

**分析步骤** 1. 获取 AD GWAS loci。 2. 区分 coding variants 和 noncoding
variants。 3. 获取 APP、PSEN1、PSEN2、APOE、TREM2 等蛋白质序列。 4. 将
coding variants 映射到 amino acid positions。 5. 进行 WT / mutant
structure comparison。 6. 分析 protein stability、binding interface 和
functional domains。 7. 整合 single-cell RNA-seq、bulk
RNA-seq、proteomics。

**预期结果**

一个 Genomics-to-Structure-to-Function 的综合分析框架。

难度：中高；建议 3--6 周。

# Part 8. 核心术语词典

  English terminology                中文翻译
  ---------------------------------- --------------------
  Protein folding                    蛋白质折叠
  Protein conformation               蛋白质构象
  Polypeptide                        多肽
  Amino acid residue                 氨基酸残基
  Secondary structure                二级结构
  Tertiary structure                 三级结构
  Quaternary structure               四级结构
  Alpha helix                        α 螺旋
  Beta sheet                         β 折叠
  Intrinsically disordered protein   内在无序蛋白
  Protein domain                     蛋白质结构域
  Binding pocket                     结合口袋
  Active site                        活性位点
  Protein-protein interaction        蛋白质相互作用
  Molecular docking                  分子对接
  Molecular dynamics                 分子动力学
  Structural alignment               结构比对
  Root mean square deviation         均方根偏差
  TM-score                           拓扑结构相似性评分
  Cryo-electron microscopy           冷冻电子显微镜
  Cryo-electron tomography           冷冻电子断层成像
  Structural polymorphism            结构多态性
  Amyloid fibril                     淀粉样纤维
  Protein aggregation                蛋白质聚集
  Protofilament                      原丝
  Post-translational modification    翻译后修饰
  Phosphorylation                    磷酸化
  Conformational change              构象变化
  Ligand binding                     配体结合
  Binding affinity                   结合亲和力

# Part 9. 核心参考资料

## 基础结构生物信息学

1.  [EMBL-EBI Structural Bioinformatics
    Training](https://www.ebi.ac.uk/training/events/structural-bioinformatics-2025/)：系统学习结构数据、预测、比较和验证。
2.  [RCSB PDB-101](https://pdb101.rcsb.org/)：PDB
    数据、结构文件和分子结构学习。
3.  [RCSB Protein Data
    Bank](https://www.rcsb.org/)：主要实验结构数据库。
4.  [AlphaFold DB](https://alphafold.ebi.ac.uk/)：AI-predicted protein
    structures。

## AD 结构研究

5.  Fitzpatrick et al. (2017), *Cryo-EM structures of Tau filaments from
    Alzheimer's disease brain*. Nature.
6.  Scheres et al. (2023), *Molecular pathology of neurodegenerative
    diseases by cryo-EM of amyloids*. Nature.
7.  Gilbert et al. (2024), *CryoET of β-amyloid and tau within
    postmortem Alzheimer's disease brain*. Nature.
8.  Kunach et al. (2024), *Cryo-EM structure of Alzheimer's disease tau
    filaments with PET ligand MK-6240*. Nature Communications.

# 总结：建议的学习重点

不建议从传统的结构生物学基础课程重新开始。应利用既有 RNA/DNA
项目经验，集中补足结构分析和疾病机制知识。

  -------------------------------------------------------------------------------
  研究能力                            重点内容
  ----------------------------------- -------------------------------------------
  Genomics / Transcriptomics          Gene、variant、expression、splicing、GWAS

  Protein Structure Informatics       PDB、AlphaFold、structure
                                      alignment、protein interaction

  Disease Mechanism                   Aβ、Tau、APOE、TREM2、protein aggregation

  Integrative Bioinformatics          Genotype → Protein structure → Function →
                                      Disease phenotype
  -------------------------------------------------------------------------------

建议将 **APOE + Tau + AD-associated variants** 作为三个切入点：

-   **APOE** 适合学习 variant-driven protein structural analysis。
-   **Tau** 适合学习有挑战性的 protein conformational biology。
-   **AD-associated variants** 适合发挥已有 genomic projects 的经验。

不要把 AD 的研究简化成 Aβ42 的聚集。更有价值的问题，是 genetic
variation、protein conformation、protein-protein interaction、cellular
environment 和 disease progression 之间的联系。

**推荐下一步实战：APOE3 vs APOE4 结构生物信息学分析**------从 UniProt
下载序列、获取 PDB/AlphaFold 结构、用 PyMOL 可视化、用 Biopython
比较突变位点，最后分析结构差异与 AD 风险之间的关系。
