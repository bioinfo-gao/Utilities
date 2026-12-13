#!/usr/bin/env bash
# =============================================================================
# 06_sashimi_plots.sh  --  目标基因区域的 sashimi 图
# =============================================================================
#
# 【目标】
#   目视核对剪接结论：覆盖度曲线 + junction 弧线（标读段数），按组叠加。
#   当时用来展示各化合物下 HTT 的 poison exon 区域，
#   并回答"为什么 HTT 没被判为 DSG"。
#
# 【在流程中的位置】
#   03 得到 DSG 名单（或发现预期基因缺席）→ 【06 本脚本】看原始读段证据
#
# 【输入】
#   环境变量 GTF     注释文件
#   $1 bams.tsv      无表头三列：标签 <TAB> BAM 路径 <TAB> 组名   如 DMSO_1  /x/DMSO-1.bam  DMSO
#   $2 REGION        chr:start-end
#   $3 OUT           可选，输出前缀，默认 sashimi
#   当前目录还需有 palette.txt：第一列一组一个颜色（R 颜色名或十六进制）
#
# 【输出】 <OUT>.pdf
#
# 【依赖】 第三方工具 ggsashimi，安装一次即可：
#   git clone https://github.com/guigolab/ggsashimi.git
#   mamba install -c bioconda pysam       （另需 R 包 ggplot2, data.table, gridExtra）
#
# 【用法】
#   GTF=annotation.gtf bash 06_sashimi_plots.sh bams.tsv chr4:3211709-3214200 HTT
#   （示例区域即当时用的 HTT exon 49/50 附近，GRCh38）
#
# 【来源】 install_and_run_ggsashimi_plot_short.sh（2023）；下面的参数是当时出图可读的那一组
# =============================================================================


# 步骤 1 · 读参数（缺必填项直接报错） ------------------------------------------

set -euo pipefail
GTF=${GTF:?set GTF=annotation.gtf}
BAMS=${1:?bams.tsv}
REGION=${2:?chr:start-end}
OUT=${3:-sashimi}


# 步骤 2 · 画图 ---------------------------------------------------------------
#   -M 2          只画 >= 2 条读段支持的 junction
#   -C 3  -O 3    按 bams.tsv 第 3 列（组名）着色并叠加
#   -A mean_j     组内取平均覆盖度
#   --shrink      压缩内含子长度，让外显子看得清

python ggsashimi.py -b "$BAMS" -c "$REGION" -g "$GTF" \
  -M 2 -C 3 -O 3 -A mean_j --shrink --alpha 0.2 \
  --base-size 16 --ann-height 1 --height 3 --width 18 -P palette.txt -o "$OUT"
