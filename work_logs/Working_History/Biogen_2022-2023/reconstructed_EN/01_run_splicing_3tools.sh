#!/usr/bin/env bash
# =============================================================================
# 01_run_splicing_3tools.sh  --  submit rMATS / LeafCutter / MAJIQ jobs for each comparison
# =============================================================================
#
# [Goal]
#   Off-target assessment of small-molecule splicing modulators: for each "treatment vs control" in comparisons.tsv,
#   find alternative splicing with three tools based on different principles, each submitted to the HPC.
#
# [Position in the workflow]
#   BAM (STAR alignment on DNAnexus, outside this script)
#            ↓
#   01  this script               exits after submitting jobs
#            ↓  after all jobs finish
#   02_make_master_table.R        run once per comparison, merges the three tools
#
# [Input]
#   $1  pipeline.env      BAM directory, reference files, resources and scheduler settings
#   $2  comparisons.tsv   three columns: treatment prefix  control prefix  output name
#   $3  (optional) tools to run, default rmats,leafcutter,majiq
#
# [Output]  ${OUT_ROOT}/<comparison>[_exc<excluded replicate>]/
#   rmats/  leafcutter/  majiq_v1/  logs/
#
# [Steps]
#   Step 0  read config
#   Step 1  two helper functions: find BAMs by prefix, submit a job
#   Step 2  loop over comparisons
#     2a    rMATS        detect five event types directly from BAM
#     2b    LeafCutter   extract junctions → cluster → differential test → visualization data
#     2c    MAJIQ v1     build → deltapsi → export tsv at several cutoffs
#
# [Caution]
#   * Tools with existing results are skipped (resume). rMATS checks that the result files are non-empty;
#     LeafCutter and MAJIQ only check that the directory exists; after a failed run, move it away before rerunning.
#   * Group order: rMATS b1 = control, b2 = treatment; LeafCutter and MAJIQ also put control first.
#
# [Usage]
#   bash 01_run_splicing_3tools.sh 00_config/pipeline.env 00_config/comparisons.tsv [rmats,leafcutter,majiq]
#
# [Source] rebuilt from pipelines_qsub/2022-03-02-ZG_verified/argparse_wrapper_qsub_{rmats,majiq}_ZG_model.sh,
#   argparse_wrapper_qsub_leafcutter_Yarrow_ZG_model.sh, splicing/run.01..06, and the shared pipeline written by a colleague
#   sub.biogen_splicing_pipeline_mry_alltools_v3_DHmod.py (tool parameters copied from it).
# =============================================================================


# Step 0 · Read config ---------------------------------------------------------

set -euo pipefail                         # Stop on any failed command or undefined variable
source "$(realpath "$1")"                 # Load all variables of pipeline.env
CMP=$2
TOOLS=${3:-rmats,leafcutter,majiq}


# Step 1 · Helper functions ----------------------------------------------------

# Find BAMs by sample prefix; return a space-separated list.
# If EXCLUDE_PATTERN is non-empty, remove matching samples (e.g. drop rep4 to turn 4 vs 4 into 3 vs 3)
bams() {
  local l
  l=$(ls "${BAM_DIR}"/"$1"*.bam)
  [[ -n "${EXCLUDE_PATTERN}" ]] && l=$(printf '%s\n' $l | grep -v "${EXCLUDE_PATTERN}")
  echo $l
}

# Submit one job.  $1 job name   $2 log directory   $3 full command to run
# SGE (qsub) in 2022, Slurm (sbatch) from 2023; both supported
submit() {
  mkdir -p "$2"
  if [[ ${SCHEDULER} == slurm ]]; then
    sbatch -J "$1" -o "$2/%x.%j.out" -c "${THREADS}" --mem="${MEM}" -t 11-08:00:00 --wrap "$3"
  else
    echo "$3" | qsub -N "$1" -o "$2" -j y -l h_rt=272:00:00 -l h_vmem="${MEM}" -pe thread "${THREADS}" -V
  fi
}


# Step 2 · Submit per comparison -----------------------------------------------
# ALT = treatment prefix, REF = control prefix, NAME = output directory; lines starting with # are comments

grep -v '^#' "$CMP" | while IFS=$'\t' read -r ALT REF NAME; do
  [[ -z "${ALT}" ]] && continue
  OUT=${OUT_ROOT}/${NAME}${EXCLUDE_PATTERN:+_exc${EXCLUDE_PATTERN}}
  mkdir -p "$OUT"
  A=$(bams "$ALT")
  R=$(bams "$REF")
  echo "[$NAME] alt n=$(wc -w <<<"$A")  ref n=$(wc -w <<<"$R")"     # Check the number of samples per group before submitting


  # ---- 2a. rMATS --------------------------------------------------------
  # Version then 4.0.2. Downstream reads only the JCEC tables (junction + exon-body reads)
  if [[ ",$TOOLS," == *,rmats,* && ! -s $OUT/rmats/SE.MATS.JCEC.txt ]]; then
    # rMATS needs the BAMs of each group in a comma-separated text file
    tr ' ' ',' <<<"$A" > "$OUT/b_alt.txt"
    tr ' ' ',' <<<"$R" > "$OUT/b_ref.txt"
    # b1 = control, b2 = treatment (same as rmatsFile() of the shared pipeline)
    submit "rmats_${NAME}" "$OUT/logs" "rmats.py --b1 $OUT/b_ref.txt --b2 $OUT/b_alt.txt --gtf ${GTF} --od $OUT/rmats -t ${READ_TYPE} --readLength ${READ_LENGTH} --nthread ${THREADS} --tstat ${THREADS}"
  fi


  # ---- 2b. LeafCutter ---------------------------------------------------
  # Annotation-independent; uses junction reads only. The whole chain is built as one string CMD and submitted once
  if [[ ",$TOOLS," == *,leafcutter,* && ! -d $OUT/leafcutter ]]; then
    LC=$OUT/leafcutter
    mkdir -p "$LC"
    : > "$LC/groups_file.txt"               # Sample → group
    : > "$LC/juncfiles.txt"                 # List of junction files, one per sample
    CMD="cd $LC"

    # regtools extracts junctions from each BAM (anchor >= 8 bp, intron 50-500000 bp);
    # rows with unknown strand ('?') are removed. Control group first, then treatment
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

    # Introns sharing splice sites are grouped into clusters (>= 50 reads per cluster)
    CMD+="; python leafcutter_cluster_regtools.py -j juncfiles.txt -m 50 -o junc2clust -l 500000 --checkchrom=True"
    # Differential test between groups (-i/-g: min samples with coverage / min samples per group)
    CMD+="; Rscript leafcutter_ds.R --num_threads ${THREADS} --exon_file ${LEAFCUTTER_EXONS} -i 2 -g 2 -o leafcutter_ds_res junc2clust_perind_numers.counts.gz groups_file.txt"
    # Produce leafviz.Rdata (script 02 takes cluster gene annotation from it)
    CMD+="; Rscript prepare_results.R -m groups_file.txt -o leafviz.Rdata -f 1 junc2clust_perind_numers.counts.gz leafcutter_ds_res_cluster_significance.txt leafcutter_ds_res_effect_sizes.txt ${LEAFCUTTER_EXONS%exons.txt.gz}"
    # Sample names in groups_file must match the counts column names (the shared pipeline strips .bam from the file name)
    submit "leafcutter_${NAME}" "$OUT/logs" "$CMD"
  fi


  # ---- 2c. MAJIQ v1 -----------------------------------------------------
  # Models LSVs (local splicing variations); outputs the PSI posterior of each junction
  if [[ ",$TOOLS," == *,majiq,* && ! -d $OUT/majiq_v1 ]]; then
    MJ=$OUT/majiq_v1
    mkdir -p "$MJ"
    BD=$(dirname "$(echo $A | cut -d' ' -f1)")          # Directory of the first BAM

    # config.txt: read length, BAM directory, genome, sample names of both groups
    { echo "[info]"
      echo "readlen=${READ_LENGTH}"
      echo "bamdirs=${BD}"
      echo "genome=${GENOME_FA}"
      echo "[experiments]"
      echo "reference=$(for b in $R; do basename "$b" .bam; done | paste -sd,)"
      echo "alternative=$(for b in $A; do basename "$b" .bam; done | paste -sd,)"
    } > "$MJ/config.txt"

    # build: splicegraph; deltapsi: compare the two groups by the sample names in config
    CMD="cd $MJ; majiq build ${GFF3} -c config.txt -o build -j ${THREADS}"
    CMD+="; majiq deltapsi -grp1 \$(ls build/*.majiq | grep -f <(sed -n 's/^reference=//p' config.txt | tr , '\n')) -grp2 \$(ls build/*.majiq | grep -f <(sed -n 's/^alternative=//p' config.txt | tr , '\n')) -j ${THREADS} -o . -n reference alternative"
    # One tsv per dPSI cutoff, with the cutoff in the file name for script 02
    for c in ${MAJIQ_CUTOFFS}; do
      CMD+="; voila deltapsi reference_alternative.deltapsi.voila -s build/splicegraph.hdf5 -o voila_$c --threshold $c && cp voila_$c/reference_alternative.deltapsi.tsv cutoff_${c}_reference_alternative.deltapsi.tsv"
    done
    submit "majiq_${NAME}" "$OUT/logs" "$CMD"
  fi
done

# Next step (after all jobs finish, once per comparison):
#   Rscript 02_make_master_table.R --in_dir $OUT --out_prefix $NAME --majiq_cutoffs "0.1 0.2 0.3 0.4"
