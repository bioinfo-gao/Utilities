# Case Western 2015–2016：血脑屏障（BBB）通透性预测代码索引

> 2026-12-08 整理。`original_recovered/` 是原件，只做过**去重**，内容未改，**全部未运行**。
> 对应论文：Gao, Chen, Cai, Xu. *Bioinformatics* 33(6):901–908, 2017（用 SIDER 副作用 + 适应证作特征预测药物能否穿过血脑屏障）。
> 本阶段的两块核心工作：**① 药名字符串匹配（Python）**——把训练/验证集的药名对到 PubChem CID，再对到 SIDER；**② 机器学习（Java + Weka）**——SVM 重复 1000 次随机划分，统计准确率/AUC/F 值。

## 1. 整体流程与脚本对应

| 阶段 | 做什么 | 脚本（相对 `original_recovered/`） |
| :--- | :---: | :---: |
| A 副作用分组 | 把 SIDER 的 PT（首选术语）按 MedDRA 的 HLGT 归并成类别；Nervous/Psychiatric 合并后是 43 个 CNS 类别，同法可做 Endocrine/Eye/Social | `python_…/SIDER/get_Nervous_group.py`、`get_Pyschiatic_group.py`、`step4_get_endo-sye_social_Nervous_group.py`；`python_…/grouping/step4_…`（同名脚本，另有 Social 的输入）。结果 = `data_small/CNS_grouping.tsv`（43 行） |
| B 每药副作用向量 | 对每个药（CID）数它在 43 类里各有多少条副作用 | `SIDER/step5_get_CNS_43Catrgeory1.py`、`CNS/step5b_…contain_no_CNS-drugs.py`（不含 CNS 药的版本）→ `step6_get_CNS_43Cate_in_line.py`（每药一行）→ `step7_sort_side_effects_on_categroy.py`（输出长度 43 的计数向量） |
| C 药名 → CID（字符串匹配） | 药名转小写、去空格，与 `CID-Synonym-filtered` 的同义词表**精确相等**匹配；匹配不到的写空 | `grouping/stepW-get-CID.py`（logBB 训练集）、`SIDER/stepE4_ZhenList_fetch_CID.py`、`2006-2004-data-for-validation/stepX3_2006Abram_fetch_CID.py`、`stepX4_2004Winker_fetch_CID.py`；2016 邮件版 `email_2016_code_versions/step1_FDA_DrugCIDFetch.py`（把 `CID|药名` 拆成 药名→CID 表）、`step2_getCID_from_drugName.py`（精确小写匹配，带上药物类别） |
| D CID → SIDER 药名 | 验证集的 CID 在 SIDER 药表里找首选药名 | `SIDER/stepE5_2002DonigerToSIDER.py`（Doniger 2002）、`2006-2004-…/stepY1_2004WinklerToSIDER4.py`、`stepY3_2006AbrahamToSIDER.py` |
| E 取训练/验证特征 | 按药名表从副作用向量表/适应证表里取出对应行，拼成训练/验证 csv | `CNS/stepP9_fetch_CNS_43_cat.py`（副作用特征）、`stepP10_fetch_Indications_CNS_43_cat.py`（适应证特征）、`grouping/step8_fetch_traind_list_and_remainder.py`（训练集与余下药物） |
| F 特征合并与相关性 | 把相近特征合并成 10 个“纯”特征；算每个特征与类别的相关系数（`numpy.corrcoef`） | `grouping/step9e2_merge_pure_in_group.py`、`step10_grouping_of_selected.py` |
| G 机器学习 | Weka SMO（SVM）：每轮对数据 70% 重采样做训练、取反得到另外 30% 做测试；保存/读回模型；记录训练/测试的准确率、AUC、F 值；1000 轮后给均值和标准差 | `java_weka_github/**/SaveLoadModel_*.java`（各变体见 §3） |
| H 显著性检验 | 对各特征组合保存下来的 1000 个测试准确率/AUC 做成对 t 检验（commons-math3 `TestUtils.tTest`） | `java_weka_github/P_Value.java`（9 种化学特征/CNS/适应证组合）、`P_Value2.java`（Doniger 三种组合）、`chemistry_0327/P_Value.java` |

读法提示：Python 脚本都把输入输出文件名硬编码在 `main()` 里，换数据要改源码；不少脚本顶部有一排被注释掉的 `open(...)`，是当时用同一个脚本跑 Nervous/Endo/Eye/Social 各种组合留下的痕迹，**以未注释的那一行为准**。

## 2. Python 脚本（`python_CASE-BBB-prediction-code/`，25 个）

| 目录 | 文件数 | 说明 |
| :--- | :---: | :---: |
| `SIDER/` | 8 | 阶段 A、B、C、D：get_Nervous_group / get_Pyschiatic_group（读 `PT$HLGT` 两列表，输出 HLGT→PT 列表）、step4–step7、stepE4、stepE5 |
| `CNS/` | 5 | 阶段 B、E：step5b、step6、step7、stepP9、stepP10（顶部文件名已指向 Doniger 2002 验证集） |
| `grouping/` | 8 | 阶段 A、B、C、E、F：step4–step8、step9e2、step10、stepW-get-CID |
| `2006-2004-data-for-validation/` | 4 | 阶段 C、D：2006 Abraham 与 2004 Winkler 两个独立验证集的 CID 匹配与 SIDER 映射 |

## 3. Java 变体（`java_weka_github/`，32 个）

所有 `SaveLoadModel_*.java` 的骨架相同（1000 轮 Resample 70/30 + SMO + 存/读模型 + 统计），**区别只在读哪个 csv**（路径里的 `C:/Users/User/Dropbox/Maching-Learning-Weka/...` 是当年的本地路径，已不存在）：

| 目录 | 文件数 | 数据集 | 特征 |
| :--- | :---: | :---: | :---: |
| `S0304Final/` | 3 | 2016-03-04 定稿，2002 年数据（路径含 `2016-02-28-data/2002`） | 43CNS、Indications、43CNS+Indications |
| `S0320_Final/` | 3 | 2016-03-20，**4 个训练集 + 2 个验证集**（`2003-2006-2005-2004-logB-…without-2015Hao`） | 同上 |
| `S0320_Final_Kernel_Radical/` | 3 | 同 `S0320_Final` 的 CNS 数据 | **只换核函数**：`SaveLoadModel_43CNS_Zhen_160304.java` = RBF 核（`-C 1.0 -L 0.0010 -P 1.0E-12 -N 0 -V -1 -W 1`，核参数 `-C 250007 -G 0.01`）；`…Normalized_PolyKenel.java` = NormalizedPolyKernel；`…puk_kernel.java` = Puk 核 |
| `chemistry_0327/` | 7 | 2016-03-06 Doniger 数据 | 43CNS、化学描述符、适应证及其组合；含 `P_Value.java` |
| 根目录 `SaveLoadModel_*_Doniger_0306_NO_CNS.java` | 5 | 2016-03-06 Doniger（路径含 `Doniger-NO-CNS`，推测为去掉 CNS 药物，未核对数据） | 43CNS+化学、化学、化学+适应证、适应证、43CNS |
| `SOC_1208_with_0125/` | 6 | 26 个 SOC（系统器官类）特征版 | SOC、SOC 的 4 特征/10 特征子集、SOC+适应证、适应证；`…SOC_test.java` 是只跑 5 轮的试运行 |
| `SOC_2002_Doniger/` | 3 | Doniger 2002 数据的 SOC 版 | SOC、适应证、SOC+适应证 |
| 根目录 `P_Value.java`、`P_Value2.java` | 2 | 见阶段 H | — |

## 4. 其余目录

| 目录 | 文件数 | 说明 |
| :--- | :---: | :---: |
| `email_2016_code_versions/` | 6 | 2016 年一封邮件里的 Python 版本（`15508e0f9675134d`）：step1、step2、step5（Endo/Eye 版）、step6、step7、step8。**这批里 step1、step2 在 GitHub 仓库中不存在**；step5–8 与仓库里对应脚本不完全相同（step5、step7 已 diff 确认有差异：邮件版 step5 读 `CNS_endo_eye_Category_count_in_line.tsv`，即 CNS+Endo+Eye 组合；仓库版读 0323 数据；step6、step8 未逐行比对），两版都保留 |
| `data_small/` | 4 | 小数据，便于理解格式：`CNS_grouping.tsv`（43 个 CNS 类别及其 PT 列表）、`2002-Doniger-for-validation-43CNS.csv`（Doniger 2002 验证集的 43 维特征，约 90 个药）、`2002-Doniger_Name_CID_TO-SIDER-…csv`（药名-CID-SIDER 映射）、`2003-2006-2005-2004-logB-drug_CID-without-2015Hao.tsv`（logBB 训练药名-CID 表，约 212 行） |

## 5. 去重、未保存与未验证疑点

| 项目 | 说明 |
| :--- | :---: |
| 已删除的完全重复副本 | 8 个，逐条记录在 [DUPLICATES_removed.tsv](DUPLICATES_removed.tsv)。另有 1 个无信息的 `log_info.txt`（只含一句“this file is used to recoded log information”）按垃圾处理未保存 |
| 未保存 | `rubush/`、`Rubbish/`、`BACKUP/`、`BAK0304/` 里的草稿与旧版（仍在 GitHub 仓库里）；`without-2005-BBB/` 与 `CNS/` 完全重复的目录；67 MB 的 SIDER 适应证文件、`CNS/` 下约 0.1–2 MB 的中间大表；MedDRA 授权文件 `mdhier.asc` |
| 未验证疑点（读源码所得，**没运行过**） | ① `step7` 的计数写法在不同副本里有 `+= 1`（计数）与 `=+1`（恒为 0/1）两种，需确认当年用的是哪一版；② Doniger 验证集的若干 Java 变体是否出现“训练集和测试集是同一文件”的风险，需逐个核对；③ Weka `Resample.setInvertSelection` 的语义随版本变化，需用对应版本复现；④ `stepW-get-CID.py` 里对 CID 前缀“1”的 `lstrip` 写法可能多删字符 |

## 6. 来源

- GitHub 旧账号仓库：`CASE-BBB-prediction-code`（Python、小数据）、`CASE-BBB-prediction-Java-Weka-code`（Java）。
- 邮件附件：biology.gao 2016 年邮件 `15508e0f9675134d`（Python 6 + Java 9，其中 Java 的 5 个与仓库 `chemistry_0327` 重复，`P_Value2.java` 也重复）。
