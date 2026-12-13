#!/usr/bin/env bash
# Run rMATS + LeafCutter + MAJIQ for every comparison in comparisons.tsv, one job per tool per comparison.
# Reconstructed from: pipelines_qsub/2022-03-02-ZG_verified/argparse_wrapper_qsub_{rmats,majiq}_ZG_model.sh,
#   argparse_wrapper_qsub_leafcutter_Yarrow_ZG_model.sh, splicing/run.01..06, and the shared pipeline
#   sub.biogen_splicing_pipeline_mry_alltools_v3_DHmod.py (written by colleagues; tool parameters copied from it).
# Usage: bash 01_run_splicing_3tools.sh 00_config/pipeline.env 00_config/comparisons.tsv [rmats,leafcutter,majiq]
set -euo pipefail
source "$(realpath "$1")"; CMP=$2; TOOLS=${3:-rmats,leafcutter,majiq}

bams() {  # $1 = prefix -> space-separated BAM list (optionally dropping one replicate)
  local l; l=$(ls "${BAM_DIR}"/"$1"*.bam)
  [[ -n "${EXCLUDE_PATTERN}" ]] && l=$(printf '%s\n' $l | grep -v "${EXCLUDE_PATTERN}")
  echo $l
}
submit() {  # $1 job name, $2 log dir, $3 command string
  mkdir -p "$2"
  if [[ ${SCHEDULER} == slurm ]]; then
    sbatch -J "$1" -o "$2/%x.%j.out" -c "${THREADS}" --mem="${MEM}" -t 11-08:00:00 --wrap "$3"
  else
    echo "$3" | qsub -N "$1" -o "$2" -j y -l h_rt=272:00:00 -l h_vmem="${MEM}" -pe thread "${THREADS}" -V
  fi
}

grep -v '^#' "$CMP" | while IFS=$'\t' read -r ALT REF NAME; do
  [[ -z "${ALT}" ]] && continue
  OUT=${OUT_ROOT}/${NAME}${EXCLUDE_PATTERN:+_exc${EXCLUDE_PATTERN}}; mkdir -p "$OUT"
  A=$(bams "$ALT"); R=$(bams "$REF")
  echo "[$NAME] alt n=$(wc -w <<<"$A")  ref n=$(wc -w <<<"$R")"

  # ---- rMATS (v4.0.2 at the time; JCEC tables are what the master table reads)
  if [[ ",$TOOLS," == *,rmats,* && ! -s $OUT/rmats/SE.MATS.JCEC.txt ]]; then
    tr ' ' ',' <<<"$A" > "$OUT/b_alt.txt"; tr ' ' ',' <<<"$R" > "$OUT/b_ref.txt"
    # b1 = reference, b2 = alternative  (same order as the pipeline's rmatsFile())
    submit "rmats_${NAME}" "$OUT/logs" "rmats.py --b1 $OUT/b_ref.txt --b2 $OUT/b_alt.txt --gtf ${GTF} --od $OUT/rmats -t ${READ_TYPE} --readLength ${READ_LENGTH} --nthread ${THREADS} --tstat ${THREADS}"
  fi

  # ---- LeafCutter: regtools junctions -> cluster -> leafcutter_ds (reference vs alternative)
  if [[ ",$TOOLS," == *,leafcutter,* && ! -d $OUT/leafcutter ]]; then
    LC=$OUT/leafcutter; mkdir -p "$LC"; : > "$LC/groups_file.txt"; : > "$LC/juncfiles.txt"
    CMD="cd $LC"
    for b in $R; do s=$(basename "$b" .bam); echo -e "$s\treference" >> "$LC/groups_file.txt"
      CMD+="; regtools junctions extract -a 8 -m 50 -M 500000 -s ${LEAFCUTTER_STRAND} $b -o $s.junc; grep -v '?' $s.junc > $s.tmp && mv $s.tmp $s.junc; echo $s.junc >> juncfiles.txt"; done
    for b in $A; do s=$(basename "$b" .bam); echo -e "$s\talternative" >> "$LC/groups_file.txt"
      CMD+="; regtools junctions extract -a 8 -m 50 -M 500000 -s ${LEAFCUTTER_STRAND} $b -o $s.junc; grep -v '?' $s.junc > $s.tmp && mv $s.tmp $s.junc; echo $s.junc >> juncfiles.txt"; done
    CMD+="; python leafcutter_cluster_regtools.py -j juncfiles.txt -m 50 -o junc2clust -l 500000 --checkchrom=True"
    CMD+="; Rscript leafcutter_ds.R --num_threads ${THREADS} --exon_file ${LEAFCUTTER_EXONS} -i 2 -g 2 -o leafcutter_ds_res junc2clust_perind_numers.counts.gz groups_file.txt"
    CMD+="; Rscript prepare_results.R -m groups_file.txt -o leafviz.Rdata -f 1 junc2clust_perind_numers.counts.gz leafcutter_ds_res_cluster_significance.txt leafcutter_ds_res_effect_sizes.txt ${LEAFCUTTER_EXONS%exons.txt.gz}"
    # NOTE: groups_file sample names must match the column names in the counts file (pipeline used basenames).
    submit "leafcutter_${NAME}" "$OUT/logs" "$CMD"
  fi

  # ---- MAJIQ v1: build (config.txt) -> deltapsi -> voila deltapsi tsv at several dPSI cutoffs
  if [[ ",$TOOLS," == *,majiq,* && ! -d $OUT/majiq_v1 ]]; then
    MJ=$OUT/majiq_v1; mkdir -p "$MJ"
    BD=$(dirname "$(echo $A | cut -d' ' -f1)")
    { echo "[info]"; echo "readlen=${READ_LENGTH}"; echo "bamdirs=${BD}"; echo "genome=${GENOME_FA}"; echo "[experiments]"
      echo "reference=$(for b in $R; do basename "$b" .bam; done | paste -sd,)"
      echo "alternative=$(for b in $A; do basename "$b" .bam; done | paste -sd,)"; } > "$MJ/config.txt"
    CMD="cd $MJ; majiq build ${GFF3} -c config.txt -o build -j ${THREADS}"
    CMD+="; majiq deltapsi -grp1 \$(ls build/*.majiq | grep -f <(sed -n 's/^reference=//p' config.txt | tr , '\n')) -grp2 \$(ls build/*.majiq | grep -f <(sed -n 's/^alternative=//p' config.txt | tr , '\n')) -j ${THREADS} -o . -n reference alternative"
    for c in ${MAJIQ_CUTOFFS}; do
      CMD+="; voila deltapsi reference_alternative.deltapsi.voila -s build/splicegraph.hdf5 -o voila_$c --threshold $c && cp voila_$c/reference_alternative.deltapsi.tsv cutoff_${c}_reference_alternative.deltapsi.tsv"
    done
    submit "majiq_${NAME}" "$OUT/logs" "$CMD"
  fi
done
# After all jobs finish: Rscript 02_make_master_table.R --in_dir $OUT --out_prefix $NAME --majiq_cutoffs "0.1 0.2 0.3 0.4"
