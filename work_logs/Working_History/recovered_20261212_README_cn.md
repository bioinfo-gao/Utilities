# 第二轮代码恢复（2026-12-12）

## 0. 结论

- 新归档 **2,367 个文件（33 MB，notebook 输出已去掉后实占约 43 MB 磁盘）**，全部在各时期目录下的 `original_recovered_20261212/`。第一轮的文件一个没改。
- 本人在 50 个仓库里提交过的代码版本，每一个都能在 `Utilities`、`MANIFEST`、`DUPLICATES` 或 `EXCLUDED` 里查到去向（独立脚本复核，无去向 0 个）。
- **全历史另有一份镜像**：`/Work_bio/gao/code_archive/git_mirrors/`（50 个仓库：GitHub 46 + GitLab 4，含所有分支和已删除文件）。GitHub 上删库也不丢。

| 时期目录 | 新增文件 | 主要内容 |
| :--- | :---: | :---: |
| `BU_WashU_2011-2013/` | 96 | 2011 CS520 Java 作业、2012 `.doc` 作业、2012 PHP 网站、2013 Advanced Java |
| `UMass_2015/` | 5 | UMMS 仓库剩余说明、邮件正文代码 |
| `CaseWestern_2015-2016/` | 70 | Weka Java、`sample codes.zip`（2016）、`toDrXu.zip`（2017 BBB 终版） |
| `Miami_2016-2021/` | 103 | DMR 比较、PathwaySplice 本人提交、R 笔记仓库、`CC_Miami_Projects/` |
| `Biogen_2022-2023/` | 33 | `Splicing_temp` 中第一轮未收的脚本 |
| `SelfStudy_and_Athenomics_2023-2026/`（新） | 2,060 | `Python_Omics_DS`、`R_Omics_DS`、`Linux_and_Cluster_for_Omics`、`Python_Tools_Tested`、LLM、ISLP 等 |

## 1. 三张清单

| 文件 | 内容 |
| :--- | :---: |
| `recovered_20261212_MANIFEST.tsv` | 每个归档文件：来源仓库或邮件、原路径、日期、提交号或邮件 id、原始 blob、做过什么处理 |
| `recovered_20261212_DUPLICATES.tsv` | 内容完全相同、只留一份的，以及保留在哪 |
| `recovered_20261212_EXCLUDED.tsv` | 没收的每一项及原因 |

## 2. 处理口径

- **去重**：按内容哈希，只合并完全相同的内容。
- **同一文件的多个历史版本**：最新版放原路径，旧版放同仓库的 `_earlier_versions/`，文件名带日期和提交号。
- **notebook**：去掉输出和内嵌图片，保留代码与 markdown。带输出的原件在镜像里。
- **隐藏文件**：`.bashrc` 改名为 `dot_bashrc`（否则提交时会被 hook 挡掉）。
- **口令与令牌**：打码为 `REDACTED`；私钥文件整个不收（4 个）。原值仍在镜像和原仓库里。
- **第三方代码**：按提交作者邮箱过滤，别人提交的不收。**你自己提交进仓库的课程代码**（Corey Schafer、Andrew Ng、Lynda 练习等）无法与自写区分，一律收了，**不能当作个人原创对外引用**。

## 3. 没收的主要类别

| 原因 | 数量 | 说明 |
| :--- | :---: | :---: |
| 邮件正文代码少于 3 行 | 1,172 | 几乎都是招聘、通知类邮件里偶然命中关键词 |
| 文本里找不到代码或命令 | 411 | comb-p 运行参数记录、数据表、论文稿、简历 |
| 非代码类型 | 127 | zip 里的图片、表格 |
| 别人发来的文档 | 34 | 非本人作品 |
| 第三方库、图片压缩包、当前客户邮件、超大文件等 | 其余 | 见 `EXCLUDED.tsv` |

## 4. 没有查的来源（不能说"没有"）

| 来源 | 原因 |
| :--- | :---: |
| Yahoo 邮箱、Miami / BU / WashU 学校邮箱 | 没有访问入口 |
| Google Drive、Colab | 没有连接器 |
| Box、旧个人 Dropbox（`BBSR_P/`） | 无权限；当前已连接的 Dropbox 只有客户交付目录 |
| 旧笔记本、U 盘、离职单位服务器 | 不在本机 |
| `~/.bash_history`、编辑器本地历史 | 未收（当前工作记录，可能含口令） |
| CHOP（2013–2014）时期 | 上述来源里只见第一轮已收的 Perl 练习 |

## 5. 重跑方法

脚本都在 `/Work_bio/gao/code_archive/`：`mirror_clone_20261212.sh` → `gmail_code_attachments_20261212.py`、`gmail_body_and_docs_20261212.py` → `inventory_20261212.py` → `build_archive_20261212.py --dry-run` → `merge_only_20261212.py` → `verify_archive_20261212.py`。邮箱只读打开，没有改动任何邮件。
