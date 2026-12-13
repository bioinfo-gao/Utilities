#!/usr/bin/env bash
# =============================================================================
# 01_run_splicing_3tools.sh  --  每个对比提交 rMATS / LeafCutter / MAJIQ 三个作业
# =============================================================================
#
# 【目标】
#   小分子剪接调节剂的脱靶评估：对 comparisons.tsv 里的每个"处理 vs 对照"，
#   用三种原理不同的工具找可变剪接，各自提交到 HPC。
#
# 【在流程中的位置】
#   BAM（DNAnexus 上 STAR 比对，本脚本之外）
#            ↓
#   01  本脚本                    提交作业后即退出
#            ↓  全部作业结束后
#   02_make_master_table.R        每个对比运行一次，合并三工具结果
#
# 【输入】
#   $1  pipeline.env      BAM 目录、参考文件、资源与调度器设置
#   $2  comparisons.tsv   三列：处理组前缀  对照组前缀  输出名
#   $3  （可选）要跑的工具，默认 rmats,leafcutter,majiq
#
# 【输出】  ${OUT_ROOT}/<对比名>[_exc<排除的重复>]/
#   rmats/  leafcutter/  majiq_v1/  logs/
#
# 【步骤】
#   步骤 0  读配置
#   步骤 1  两个工具函数：按前缀找 BAM、提交作业
#   步骤 2  逐个对比循环
#     2a    rMATS        直接从 BAM 检测五类事件
#     2b    LeafCutter   提 junction → 聚类 → 差异检验 → 可视化数据
#     2c    MAJIQ v1     build → deltapsi → 按多个 cutoff 导出 tsv
#
# 【注意】
#   * 已有结果的工具会跳过（断点续跑）。rMATS 看结果文件是否非空；
#     LeafCutter、MAJIQ 只看目录是否存在，上次中途失败要先移走目录再跑。
#   * 分组顺序：rMATS 的 b1 = 对照、b2 = 处理；LeafCutter 与 MAJIQ 也是对照在前。
#
# 【用法】
#   bash 01_run_splicing_3tools.sh 00_config/pipeline.env 00_config/comparisons.tsv [rmats,leafcutter,majiq]
#
# 【来源】 重建自 pipelines_qsub/2022-03-02-ZG_verified/argparse_wrapper_qsub_{rmats,majiq}_ZG_model.sh、
#   argparse_wrapper_qsub_leafcutter_Yarrow_ZG_model.sh、splicing/run.01..06，以及同事写的公用流程
#   sub.biogen_splicing_pipeline_mry_alltools_v3_DHmod.py（工具参数从中照抄）。
# =============================================================================


# 步骤 0 · 读配置 -------------------------------------------------------------

set -euo pipefail                         # 任何命令失败、变量未定义即停
source "$(realpath "$1")"                 # 载入 pipeline.env 里的全部变量
CMP=$2
TOOLS=${3:-rmats,leafcutter,majiq}


# 步骤 1 · 工具函数 -----------------------------------------------------------

# 按样本前缀找 BAM，返回空格分隔的列表。
# EXCLUDE_PATTERN 非空时剔除匹配的样本（例如去掉 rep4，把 4 vs 4 改成 3 vs 3）
bams() {
  local l
  l=$(ls "${BAM_DIR}"/"$1"*.bam)
  [[ -n "${EXCLUDE_PATTERN}" ]] && l=$(printf '%s\n' $l | grep -v "${EXCLUDE_PATTERN}")
  echo $l
}

# 提交一个作业。  $1 作业名   $2 日志目录   $3 要执行的整条命令
# 2022 年用 SGE (qsub)，2023 年换成 Slurm (sbatch)，两种都支持
submit() {
  mkdir -p "$2"
  if [[ ${SCHEDULER} == slurm ]]; then
    sbatch -J "$1" -o "$2/%x.%j.out" -c "${THREADS}" --mem="${MEM}" -t 11-08:00:00 --wrap "$3"
  else
    echo "$3" | qsub -N "$1" -o "$2" -j y -l h_rt=272:00:00 -l h_vmem="${MEM}" -pe thread "${THREADS}" -V
  fi
}


# 步骤 2 · 逐个对比提交 -------------------------------------------------------
# ALT = 处理组前缀，REF = 对照组前缀，NAME = 输出目录名；# 开头的行是注释

grep -v '^#' "$CMP" | while IFS=$'\t' read -r ALT REF NAME; do
  [[ -z "${ALT}" ]] && continue
  OUT=${OUT_ROOT}/${NAME}${EXCLUDE_PATTERN:+_exc${EXCLUDE_PATTERN}}
  mkdir -p "$OUT"
  A=$(bams "$ALT")
  R=$(bams "$REF")
  echo "[$NAME] alt n=$(wc -w <<<"$A")  ref n=$(wc -w <<<"$R")"     # 提交前核对每组样本数


  # ---- 2a. rMATS --------------------------------------------------------
  # 当时版本 4.0.2。下游只读 JCEC 结果表（junction + 外显子内部读段）
  if [[ ",$TOOLS," == *,rmats,* && ! -s $OUT/rmats/SE.MATS.JCEC.txt ]]; then
    # rMATS 要求每组 BAM 写成一个逗号分隔的文本文件
    tr ' ' ',' <<<"$A" > "$OUT/b_alt.txt"
    tr ' ' ',' <<<"$R" > "$OUT/b_ref.txt"
    # b1 = 对照，b2 = 处理（与公用流程的 rmatsFile() 一致）
    submit "rmats_${NAME}" "$OUT/logs" "rmats.py --b1 $OUT/b_ref.txt --b2 $OUT/b_alt.txt --gtf ${GTF} --od $OUT/rmats -t ${READ_TYPE} --readLength ${READ_LENGTH} --nthread ${THREADS} --tstat ${THREADS}"
  fi


  # ---- 2b. LeafCutter ---------------------------------------------------
  # 不依赖外显子注释，只看 junction 读段。整条链拼成一个字符串 CMD 后一次提交
  if [[ ",$TOOLS," == *,leafcutter,* && ! -d $OUT/leafcutter ]]; then
    LC=$OUT/leafcutter
    mkdir -p "$LC"
    : > "$LC/groups_file.txt"               # 样本 → 分组
    : > "$LC/juncfiles.txt"                 # 每个样本的 junction 文件清单
    CMD="cd $LC"

    # 每个 BAM 用 regtools 提 junction（锚定 >= 8 bp，内含子 50-500000 bp），
    # 链方向不明（'?'）的行去掉。先处理对照组，再处理处理组
    for b in $R; do
      s=$(basename "$b" .bam)
      echo -e "$s\treference" >> "$LC/groups_file.txt"
      CMD+="; regtools junctions extract -a 8 -m 50 -M 500000 -s ${LEAFCUTTER_STRAND} $b -o $s.junc; grep -v '?' $s.junc > $s.tmp && mv $s.tmp $s.junc; echo $s.junc >> juncfiles.txt"
    done
    for b in $A; do
      s=$(basename "$b" .bam)
      echo -e "$s\talternative" >> "$LC/groups_file.txt"
      CMD+="; regtools junctions extract -a 8 -m 50 -M 500000 -s ${LEAFCUTTER_STRAND} $b -o $s.junc; grep -v '?' $s.junc > $s.tmp && mv $s.tmp $s.junc; echo $s.junc >> juncfiles.txt"
    done

    # 共享剪接位点的内含子聚成 cluster（每个 cluster >= 50 条读段）
    CMD+="; python leafcutter_cluster_regtools.py -j juncfiles.txt -m 50 -o junc2clust -l 500000 --checkchrom=True"
    # 组间差异检验（-i/-g：最少有覆盖的样本数 / 每组最少样本数）
    CMD+="; Rscript leafcutter_ds.R --num_threads ${THREADS} --exon_file ${LEAFCUTTER_EXONS} -i 2 -g 2 -o leafcutter_ds_res junc2clust_perind_numers.counts.gz groups_file.txt"
    # 生成 leafviz.Rdata（02 脚本从中取 cluster 的基因注释）
    CMD+="; Rscript prepare_results.R -m groups_file.txt -o leafviz.Rdata -f 1 junc2clust_perind_numers.counts.gz leafcutter_ds_res_cluster_significance.txt leafcutter_ds_res_effect_sizes.txt ${LEAFCUTTER_EXONS%exons.txt.gz}"
    # groups_file 里的样本名必须与 counts 文件的列名一致（公用流程用文件名去掉 .bam）
    submit "leafcutter_${NAME}" "$OUT/logs" "$CMD"
  fi


  # ---- 2c. MAJIQ v1 -----------------------------------------------------
  # 按 LSV（局部剪接变异）建模，输出每条 junction 的 PSI 后验
  if [[ ",$TOOLS," == *,majiq,* && ! -d $OUT/majiq_v1 ]]; then
    MJ=$OUT/majiq_v1
    mkdir -p "$MJ"
    BD=$(dirname "$(echo $A | cut -d' ' -f1)")          # 取第一个 BAM 所在目录

    # config.txt：读长、BAM 目录、基因组、两组样本名
    { echo "[info]"
      echo "readlen=${READ_LENGTH}"
      echo "bamdirs=${BD}"
      echo "genome=${GENOME_FA}"
      echo "[experiments]"
      echo "reference=$(for b in $R; do basename "$b" .bam; done | paste -sd,)"
      echo "alternative=$(for b in $A; do basename "$b" .bam; done | paste -sd,)"
    } > "$MJ/config.txt"

    # build：建 splicegraph；deltapsi：按 config 里的样本名分两组比较
    CMD="cd $MJ; majiq build ${GFF3} -c config.txt -o build -j ${THREADS}"
    CMD+="; majiq deltapsi -grp1 \$(ls build/*.majiq | grep -f <(sed -n 's/^reference=//p' config.txt | tr , '\n')) -grp2 \$(ls build/*.majiq | grep -f <(sed -n 's/^alternative=//p' config.txt | tr , '\n')) -j ${THREADS} -o . -n reference alternative"
    # 每个 dPSI cutoff 导出一份 tsv，文件名带 cutoff 供 02 脚本读取
    for c in ${MAJIQ_CUTOFFS}; do
      CMD+="; voila deltapsi reference_alternative.deltapsi.voila -s build/splicegraph.hdf5 -o voila_$c --threshold $c && cp voila_$c/reference_alternative.deltapsi.tsv cutoff_${c}_reference_alternative.deltapsi.tsv"
    done
    submit "majiq_${NAME}" "$OUT/logs" "$CMD"
  fi
done

# 下一步（所有作业结束后，每个对比一次）：
#   Rscript 02_make_master_table.R --in_dir $OUT --out_prefix $NAME --majiq_cutoffs "0.1 0.2 0.3 0.4"
