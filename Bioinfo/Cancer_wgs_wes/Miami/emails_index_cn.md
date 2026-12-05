# Miami 时期 WES / waterfall 相关邮件索引（说明）

索引文件：`emails_index.tsv`（13 封，列：uid、date、subject、project、collaborators、topic、read_body、gmail_link）。
邮箱：biologygao@gmail.com。`read_body=yes` 表示读过正文；`no` 表示仅见标题（同一线程）。**所有附件（含 waterfall 图原邮件的附件）均未读**，本目录中的 `waterfall1jpg.jpg`、`waterfall2.png`、`Analysis_WES-matched-normal-2020-09-09.md` 是用户另行提供的文件。

## 按项目
| 项目 | 邮件数 | 合作者 | 备注 |
| :--- | :---: | :---: | :--- |
| Endometrial WES | 2 | Sophia George (PhD)、Matthew Schlumbrecht (MD) | concordance score、mutation burden |
| Tumoroid WES | 2 | Ban、Chen | WES 结果线程 |
| maftools oncoplot (waterfall) | 1 | 内部 | 带侧边条形图的突变热图代码 |
| WES pipeline | 1 | Yuguang Ban、Xi Steven Chen、Lily Wang | 2019-03：bwa+GATK 预处理、Mutect 调用、下游过滤注释三步；原为小鼠数据建立，GATK 人源参数需另行优化 |
| 自学笔记 | 5 | 自己 | 2018-07 Genestack WES 教程链接；2019-05 GATK4 data-processing 链接（仅链接，不能证明做过项目） |
| 背景/非 WES | 2 | 见 tsv | 组会邀请；Toborek 实验室 RNA-seq IPA 项目（2021） |

## 与 Survival 索引的关系
前 6 封与 `/home/gao/Utilities/Bioinfo/Survival/Miami/emails_index.tsv` 中 B1–B3 类重叠；那边保留生存分析相关全集，本表只按 WES/waterfall 重组。两边的重叠行以 uid 为准，改动时请同步。

## 搜索覆盖与局限
- 本轮用单词关键词搜索：maftools、waterfall、oncoplot、Mutect、ANNOVAR、mutation、exome、endometrial、swab、tumoroid、vcf、somatic、gatk、concordance、vaginal、Benigh、Schlumbrecht、Jaccard。除上表外的命中均为 2015 年 CWRU GBM 线程、招聘邮件或新闻简报，已排除。
- 未检查的候选：17e288ed53ab3915（Template GEO）、17e2e25ff285d9b5，仅见于搜索结果，未读正文，未收录。
- Gmail MCP 读不到附件，因此 waterfall 图在邮件中的原图、队列规模和分组细节仍无法从邮件确认。
