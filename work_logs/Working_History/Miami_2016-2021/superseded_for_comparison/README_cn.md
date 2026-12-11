# superseded_for_comparison（旧版对照，不进任何交付）

| 旧版 | 是什么 | 为什么被替换 | 怎么对照 |
| :--- | :---: | :---: | :---: |
| `reconstructed_scripts/v1_20261208_before_email_originals/01_bulk_RNAseq/01_align_count_STAR_featureCounts.sh` | 2026-12-08 上午的第一版重建 | 没有 Trimmomatic、没写版本；当天下午找回的客户报告写明 FastQC → Trimmomatic 0.32 → STAR 2.5.0 → featureCounts 1.5.0 | 与 `reconstructed/01_bulk_RNAseq/01_*.sh` 做 `diff` |
| `reconstructed_scripts/v1_20261208_before_email_originals/05_survival/02_gene_expression_survival_cohort.R` | 以为原代码已丢失时写的重建 | 默认四分位分组、普通 log-rank、输入是通用表；找回的原件 `analysis6.R` 用中位数分组、DESeq2 size factor 标准化计数、Cox score test | 与 `reconstructed/05_survival/02_*.R` 做 `diff`，并对照 `original_recovered/10_email_forwards_2022-01/a_code_by_ZG/Schatz_DLBCL_survival_analysis6.R` |
| `README/v1_20261208_before_email_originals/README_Miami_workflows_cn.md` | 读邮件附件之前的 README | 它的 §5 把后来找到的几项列成了"恢复不了" | 与 `../README_Miami_workflows_cn.md` 做 `diff` |
| `README/v2_20261208_before_2022_docs_round/README_Miami_workflows_cn.md` | 第二版 README（读完邮件附件后） | 没有写入同日第三轮补到的 8 个 2021–2022 方法文档、CEACAM1 稿件说明和 2 个新脚本；原件总数写成 74（实测应为 73） | 与 `../README_Miami_workflows_cn.md` 做 `diff` |

以上都是修改前原样复制的文件，不是重新生成的。
