# Peng Zhang 剪接项目（2017-07，Ban 分派给 ZG）—— 只有工作步骤，没有代码

证据：邮件 17e2e683fbf6f22b（E1，正文已读）。代码与结果文件未找到。

| 步骤 | 内容（邮件原述） | 若今天重做的对应工具 |
| :--- | :---: | :---: |
| 1 | 整理已有 rMATS + DEXSeq 结果：2015 批 185 个基因；2016+2017 合并 95 个基因 | rMATS 4.x `--b1/--b2`；DEXSeq `DEXSeqDataSetFromHTSeq` |
| 2 | 汇总为 5 类剪接事件（SE、RI、MXE、A5SS、A3SS） | 同 Biogen `02_make_master_table.R` 的 rMATS 部分 |
| 3 | DEXSeq 作图（外显子使用度） | `plotDEXSeq(res, gene, fitExpToVar="condition", displayTranscripts=TRUE)` |
| 4 | 取事件序列跑 MEME 找 motif | `bedtools getfasta -s` + 本目录上一级 `06_motif_MEME_FIMO/01_meme_fimo.sh` |

论文对应：PathwaySplice（Yan et al., Bioinformatics 2018；ZG 第三作者）—— 方法学是该组的工作，ZG 角色是作者之一。
