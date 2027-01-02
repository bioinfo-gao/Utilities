# 三套科研作图 Skill 的侧重点与 V21 配色兼容性

更新日期：2027-01-01

## 结论

这三套东西处于不同层次：`scientific-figure-making` 定义本机作图规范和可复用检查；`scipilot-figure-skill` 主要负责数据画像、选图建议和出版格式/视觉检查；`AgentFigureGallery` 主要负责检索视觉参考、记录人工审美反馈并生成个人风格记忆。它们可以配合，但不应成为三套并列的配色权威。

**用户制定的 V21 是新图的唯一默认离散调色板。** SciPilot 的 Okabe-Ito / seaborn colorblind 默认值与 V21 直接冲突；AgentFigureGallery 根据参考图和个人 `taste_tokens` 推荐的颜色可能冲突，属于条件性冲突；`scientific-figure-making` 顶层规则与 V21 一致，但其旧版 `house-style.md` 仍有一段蓝/绿/红/灰配色说明，与当前 V21 规则冲突。新图按顶层 V21 规则及其 canonical 色卡执行。

## 三者的工作侧重点

| 比较项 | `scientific-figure-making` | `scipilot-figure-skill` | `AgentFigureGallery` |
| :--- | :---: | :---: | :---: |
| 核心角色 | 本机科研作图规范、R/Python 辅助函数与检查规则 | 数据画像、选图建议、绘制配方、出版检查和视觉复核 | 视觉参考检索、个人审美偏好学习、出图后的偏好反馈 |
| 主要输入 | 作图任务、数据、已有项目的颜色语义和输出要求 | CSV / Excel / DataFrame、论证目标、期刊目标 | 绘图任务、plot type、参考筛选条件和人工选择 |
| 主要产出 | 可追溯绘图脚本、V21 颜色映射、跨 panel 检查和 PDF/SVG/预览图 | profile 报告、图型建议、绘图脚本、形式与视觉检查结果 | 参考 bundle、候选图与脚本、个人 `LIVING_STYLE_GUIDE.md`、反模式记录 |
| 主要优势 | 规则明确，颜色语义和 panel 一致性有本机专用约束 | 画图前先看数据和论点；程序检查与读最终 PNG 的复核闭环 | 能借真实参考图讨论布局、信息层级和密度；人工 like/reject 可以积累偏好 |
| 主要边界 | 不代替按具体研究问题判断统计模型；旧 house-style 部分需要服从较新的 V21 定稿 | `n<10` 等图型门槛是上游启发式；不能取代实验设计、独立样本单位和统计判断 | 视觉相似不等于科学合适；核心是风格参考，不是数据证据模型或统计验证 |

## 配色兼容性

### `scientific-figure-making`：顶层规则一致，参考文件有遗留冲突

顶层 skill 将 V21 定为新项目默认，并指定唯一色值 CSV、family order、浅/中/深色调和 R/Python 取色入口。它还要求同义 panel 共用颜色、不同语义的填充色不撞色，并禁止依赖绘图库默认色环。这些约束彼此一致。

但 [house-style.md 的旧配色段落](</home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scientific-figure-making/references/house-style.md>)仍列出蓝、绿、红粉、灰等旧色族，并在“复现上游视觉身份”中要求只使用蓝—绿—红—中性。它和 2026-11-05 定稿的 V21 十色系不一致。这个比较文档将顶层 V21 规则视为当前优先级；旧段落不作为新图默认色板。

### `scipilot-figure-skill`：分类色板默认值直接冲突

SciPilot 在 `SKILL.md` 和投稿清单中指定 Okabe-Ito 或 seaborn `colorblind` 作为默认分类色板，同时建议灰度预览和线型/marker 冗余编码。**把 Okabe-Ito 或 seaborn colorblind 设为默认，会替代 V21，属于直接冲突。** 对 V21 的新图保留 V21 色值和 family order；可以借鉴冗余编码和最终图复核，但灰度或色觉可读性只有实际检查后才报告为已验证。

连续热图另当别论：V21 负责离散类别色，连续数值需要合适的 sequential 或 diverging scale。SciPilot 提到 `viridis` / `RdBu_r` 等，和本机“连续热图另选连续色标”的规则原则上不冲突，具体选哪一种仍看数据方向、零点含义和展示目的。

### `AgentFigureGallery`：没有固定色板，推荐结果可能冲突

这个 skill 让 `FigureCanvas` 使用个人 `taste_tokens.json`，并从参考 bundle 提供推荐色板；人工反馈还会更新偏好和 `LIVING_STYLE_GUIDE.md`。因此它没有一套固定的 Okabe-Ito 式默认值，但学习出的颜色 token 或参考图配色可能不是 V21。它适合帮助挑布局、层级、密度和视觉范例；颜色建议须映射回 V21，不能覆盖用户的 canonical 色值或既有类别语义。

截至本文日期，AgentFigureGallery 的 CLI、个人 taste memory 和 skill wrapper 尚未安装到本机共享目录。当前对它的比较依据是上游 skill 与文档；这里没有声称已运行其检索或偏好学习流程。

## 建议的组合顺序

1. **先由 `scientific-figure-making` 锁定边界**：使用 V21 canonical 色卡和 family order，保持跨 panel 的颜色语义，图内文字用英文；优先读取已有项目映射。
2. **用 SciPilot 帮助理解数据和论点**：检查列类型、分组样本量、分布及缺失，再讨论图型；它给出的色板默认不采纳为 V21 的替代品。
3. **如后续安装 AgentFigureGallery，再用它找视觉参考**：人工挑选布局/密度/信息层级，并查看参考脚本；从 bundle 取到的推荐 palette 仍须回到 V21 映射。
4. **最终检查仍由本机规则决定**：检查数据点和标签是否完整、同义 panel 是否一致、异义填充色是否撞色，并逐 panel 查看导出图。没有实际做的灰度/色觉测试不写成已通过。

## 当前规范的唯一颜色来源

本文不复制色值表。颜色值和顺序请回到 canonical 文件读取：

- [V21 浅/中/深色值 CSV](/home/gao/Utilities/color_and_format/top_journals/test/04_selected_three_tones_light_medium_dark_v21.csv)
- [V21 family order](/home/gao/Utilities/color_and_format/top_journals/v21_family_order.csv)
- [Python palette priority helper](/home/gao/Utilities/color_and_format/python/color_figures_with_preconfigured_sets/palette_priority.py)
- [R palette priority helper](/home/gao/Utilities/color_and_format/R/color_figures_with_preconfigured_sets/palette_priority.R)

## 来源

- 本机共享规范：[scientific-figure-making/SKILL.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scientific-figure-making/SKILL.md)、[house-style.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scientific-figure-making/references/house-style.md)、[panel-color-discipline.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scientific-figure-making/references/panel-color-discipline.md)
- 本机共享 SciPilot：[scipilot-figure-skill/SKILL.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scipilot-figure-skill/SKILL.md)、[publication_checklist.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scipilot-figure-skill/references/publication_checklist.md)、[visual_review.md](/home/gao/Utilities/AI_and_Agent/Agent_Assets/skills/scipilot-figure-skill/references/visual_review.md)
- SciPilot 上游：[GitHub SKILL.md](https://github.com/Haojae/scipilot-figure-skill/blob/main/SKILL.md)
- AgentFigureGallery 上游：[SKILL.md](https://github.com/dsadd4/agentfiguregallery/blob/main/skills/agent-figure-gallery/SKILL.md)、[HUMAN_PREFERENCE_LOOP.md](https://github.com/dsadd4/agentfiguregallery/blob/main/docs/HUMAN_PREFERENCE_LOOP.md)、[TRUST_AND_INSTALL.md](https://github.com/dsadd4/agentfiguregallery/blob/main/docs/TRUST_AND_INSTALL.md)
