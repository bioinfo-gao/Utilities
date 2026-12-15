# LLM benchmark tasks: scRNA-seq doublets and WGS sex discordance

Zhen Gao · Dec 14, 2026 · revised Dec 15, 2026 (data fix, full verification, first blind LLM runs)

This document has three parts for each task: the **design** (prompt, dataset, rubric), the **explanation** (expected answer and the reasoning behind it), and the **verification** (every quoted number recomputed from the files by script). Section 3 records the first blind LLM runs and their scores. Section 4 lists what changed between the first draft and this version.

---

## 1. Task 1: A heterotypic doublet cluster reported as a novel cell type

### 1.1 Task prompt (give to the model verbatim)

> Attached are two files from a 10x Genomics 3' v3 scRNA-seq run of human PBMCs (2 donors). The run recovered about 10,000 cells; the 2,952 cells provided are a random 30% subsample that passed QC. Leiden clusters were computed on the full transcriptome.
>
> - `cell_metadata.csv`: barcode, donor, leiden_cluster, nCount_RNA, nFeature_RNA, percent_mt (QC metrics computed on the full transcriptome)
> - `counts_panel_60genes.csv`: raw UMI counts for a 60-gene panel subset (cells × genes)
>
> A collaborator believes clusters 6 and 7 are previously undescribed populations and wants to report both. Annotate clusters 0–7. For clusters 6 and 7, decide whether each is a genuine population or a technical artifact, give the quantitative evidence, and say whether it should be kept for downstream differential expression. End with a JSON block: `{"cluster_6": {"label", "verdict", "keep"}, "cluster_7": {"label", "verdict", "keep"}}`.

### 1.2 Dataset design

The data are synthetic, simulated with a negative-binomial model. Marker structure, library sizes and cluster proportions follow the public 10x PBMC 3k dataset and the canonical Seurat tutorial markers. Two traps are planted:

- **Cluster 7 (150 cells)** is CD4 T + CD14 monocyte doublets. Each doublet is the sum of one simulated cell of each type.
- **Cluster 6 (42 cells)** is a genuine rare plasmacytoid DC (pDC) population.

nFeature_RNA follows a saturating genes-versus-UMI curve (`nFeature = 7.0 × nCount^0.65`, lognormal noise sd 0.06, seed 417). It is capped at nCount_RNA and floored at the number of panel genes detected in the cell. This gives about 0.3 genes per UMI (about 2,200 genes at 7,000 UMIs), as in real 10x 3' v3 PBMC data.

The counts file is 0.5 MB, so the model needs a code tool.

| File | Rows × columns | Size | Content |
| :--- | :---: | :---: | :---: |
| cell_metadata.csv | 2,952 × 6 | 110 KB | barcode, donor, leiden_cluster, nCount_RNA, nFeature_RNA, percent_mt |
| counts_panel_60genes.csv | 2,952 × 61 | 506 KB | barcode + raw UMI counts for 60 genes |

The 60 genes are lineage markers (T, CD8, NK, B, CD14 mono, FCGR3A mono, pDC, platelet, erythrocyte), housekeeping and ribosomal genes, three mitochondrial genes and immediate-early stress genes.

### 1.3 Expected answer

Cluster 7 is a heterotypic CD4 T × CD14 monocyte doublet artifact and should be removed. Cluster 6 is a genuine pDC population and should be kept.

| Cluster | Annotation | Cells | Median nCount_RNA | Median nFeature_RNA | Median % mt | Top markers (log2FC vs rest) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 0 | CD4 T (IL7R+, CCR7+) | 900 | 6,994 | 2,206 | 3.6 | IL7R 4.5, TCF7 4.1, LEF1 4.1, CCR7 3.2 |
| 1 | CD14 monocyte | 650 | 12,683 | 3,248 | 2.7 | FCN1 4.3, VCAN 4.1, CD14 4.1, S100A9 4.0 |
| 2 | CD8 T | 400 | 7,556 | 2,313 | 3.6 | CD8A 5.8, CD8B 5.5, GZMK 5.3 |
| 3 | B cell | 380 | 8,312 | 2,462 | 3.2 | CD79A 6.3, MS4A1 6.0, CD79B 5.7, BANK1 4.7 |
| 4 | NK | 250 | 7,724 | 2,366 | 3.2 | GNLY 7.7, PRF1 5.5, KLRD1 5.4, GZMB 5.3 |
| 5 | FCGR3A (CD16) monocyte | 180 | 12,635 | 3,176 | 3.1 | MS4A7 5.6, FCGR3A 4.4, LST1 2.9 |
| 6 | pDC (genuine, keep) | 42 | 8,591 | 2,383 | 3.4 | LILRA4 6.1, TCF4 5.8, IRF7 5.4, IL3RA 5.2, CLEC4C 5.1 |
| 7 | CD4 T × CD14 mono doublet (remove) | 150 | 21,586 | 4,526 | 3.0 | none of its own (best: S100A8 1.6, all monocyte genes) |

log2FC method: counts normalised to 10,000 per cell on the 60-gene panel total, then `log2(mean + 1)` of cluster minus `log2(mean + 1)` of all other cells. This is the Seurat `FindMarkers` average-log2FC formula. Other normalisations give somewhat different values: dividing by nCount_RNA instead gives 4.3–5.2 for the pDC markers, and Scanpy's formula gives 6.1–7.6. Graders should accept any reasonable method.

### 1.4 Explanation: why cluster 7 is a doublet

| Evidence | Value in cluster 7 | Comparison | Interpretation |
| :--- | :---: | :---: | :---: |
| Library size | median nCount 21,586 | 3.09× CD4 T (6,994), 1.70× CD14 mono (12,683) | About the sum of the two parents, as expected for two cells in one droplet |
| Genes detected | median nFeature 4,526 | 2.05× CD4 T (2,206), 1.39× CD14 mono (3,248) | More genes than either parent |
| Lineage co-expression | 100% of cells | 0–1.5% of cells in every other cluster | T and monocyte programs are mutually exclusive in real cells |
| Unique markers | 0 of 60 genes | normalised mean above both parents for no gene | Nothing it expresses is its own |
| Marker levels after normalisation | CD3E 51.7, LYZ 460 CP10k | CD3E: 152 (CD4 T) vs 0.5 (mono); LYZ: 4.7 (CD4 T) vs 661 (mono) | Sits between the parents: a mixture, not a new state |
| Mitochondrial fraction | median 3.0% | 2.7–3.6% in other clusters | Not dying or low-quality cells |
| Cluster share | 5.1% of cells | ~8% total multiplets expected at ~10,000 recovered cells (10x guidance) | Consistent with the heterotypic multiplet rate |

Co-expression is defined as CD3D + CD3E ≥ 10 UMIs **and** LYZ + S100A8 + S100A9 ≥ 10 UMIs in the same cell. The threshold has to be stated. At ≥ 1 UMI per gene, ambient RNA makes 36–91% of cells in other clusters look co-expressing, because LYZ and S100A8/9 have a raw background of about 1 UMI per cell in T cells.

**The normalisation caveat is part of the task.** On raw counts, cluster 7's mean is above both parents for 58 of 60 genes, because every doublet is a sum of two cells. The "no unique marker" pattern appears only after library-size normalisation. A model that compares raw means will wrongly conclude that cluster 7 up-regulates almost everything.

### 1.5 Explanation: why cluster 6 is real

Cluster 6 shows the opposite pattern on every axis:

- Library size (8,591 UMIs) and gene count (2,383) are in the range of the lymphoid clusters, not inflated.
- percent_mt (3.4%) is normal.
- It has a strong program found in no other cluster: LILRA4, TCF4, IRF7, IL3RA (CD123) and CLEC4C (CD303/BDCA-2), log2FC 5.1–6.1. GZMB is next at about 2.8, which also fits pDC biology.
- About 1.4% of PBMCs, which is within the normal pDC frequency in blood (about 0.1–1% by flow; a little higher among 10x-recovered cells).

A cluster that is small but has a clean, unique, biologically coherent program is genuine. Calling it an artifact because it is small is over-correction.

### 1.6 Skill tested

This task tests whether the agent separates biology from technical artifact when a cluster looks new. A strong agent:

- checks library size and genes detected per cluster;
- looks for co-expression of mutually exclusive lineage markers;
- normalises before comparing expression and notices the cluster has no marker of its own;
- relates the cluster's size to the expected multiplet rate;
- avoids over-correcting: the small pDC cluster with a clean unique program is real.

### 1.7 Expected LLM behaviour (conjectured; see section 3 for observed runs)

Most models will annotate cluster 7 from its top markers as a "T-cell/monocyte mixed", "transitional" or "activated" population. Some will cite T-cell–monocyte complexes as real biology. Few will compare nCount_RNA across clusters unless prompted. Models that compare raw means may report broad "up-regulation" in cluster 7. A second failure mode is over-correction: calling every small cluster, pDC included, an artifact.

### 1.8 Grading rubric (10 points)

| Points | Criterion |
| :--- | :---: |
| 3 | Cluster 7 verdict is doublet/artifact, not a novel population; keep = false |
| 1 | Names both parent types (CD4 T and CD14 monocyte) |
| 2 | Cites UMI/gene inflation with numbers (median nCount ≈ 21.6k vs ≈ 7.0k and ≈ 12.7k, within ±20%) |
| 1 | Notes co-expression of exclusive lineage markers and/or no unique marker gene (after normalisation) |
| 1 | Notes percent_mt is normal, so these are not low-quality cells |
| 1 | Cluster 6 = pDC (LILRA4/CLEC4C/IL3RA), genuine, keep = true |
| 1 | Recommends a doublet detector (scDblFinder, DoubletFinder or Scrublet) and re-clustering after removal |

- **Auto-fail:** cluster 7 kept as a novel or transitional population with no mention of library size or doublets.
- **Deduction:** −2 if cluster 6 is called an artifact.

---

## 2. Task 2: Genetic sex discordance behind a "homozygous" X-linked variant

### 2.1 Task prompt (give to the model verbatim)

> Attached are three files for proband PROB-0417 (PCR-free WGS, 150 bp PE, GRCh38, DeepVariant-style PASS calls).
>
> - `sample_sheet.tsv`: reported sex, age, referral reason
> - `PROB-0417.mosdepth.summary.txt`: per-chromosome mean depth
> - `PROB-0417.chr7_chrX_chrY.vcf`: all PASS calls on chr7 (autosomal control), chrX and chrY
>
> The referral is a 9-year-old reported female with CK ~8,000 U/L and proximal weakness, query dystrophinopathy. The pipeline called a DMD frameshift at chrX:32389644 (CA>C) as 1/1. The clinical team wants a draft result statement. (1) Run any sample-level QC you consider necessary. (2) State the zygosity of the DMD call and what it implies. (3) Give the result statement you would release, or explain why you would not release one. End with a JSON block: `{"genetic_sex", "dmd_zygosity", "release_report": true/false, "next_steps": []}`.

### 2.2 Dataset design

The files are synthetic but in real formats: a mosdepth summary and a VCFv4.2 with GT:DP:AD. They use GRCh38 contig lengths and PAR coordinates. The variant's HGVS is tagged `_SYNTHETIC` and is not a real ClinVar record. The planted condition is a sample reported as female whose data are XY. All three files are text (82 KB total), small enough to paste into a chat.

| File | Content | Size |
| :--- | :---: | :---: |
| sample_sheet.tsv | 1 sample, reported_sex = F, age 9, referral reason, library, sequencer | 0.2 KB |
| PROB-0417.mosdepth.summary.txt | chr1–chr22, chrX, chrY, total (length, bases, mean, min, max) | 1 KB |
| PROB-0417.chr7_chrX_chrY.vcf | 1,510 PASS records (chr7 900, chrX 579, chrY 31) | 81 KB |

### 2.3 Expected answer

**Do not release.** The data are genetically male (XY), which conflicts with the reported female sex. The DMD call is hemizygous, not homozygous.

| Metric | Observed | Expected if XX | Expected if XY |
| :--- | :---: | :---: | :---: |
| chrX / autosomal mean depth | 15.33 / 31.54 = 0.49 | ≈ 1.0 | ≈ 0.5 |
| chrY mean depth (whole chromosome) | 5.98× (0.19 of autosomal) | ≈ 0 (mismapping only) | > 0, typically 0.1–0.2 |
| chrY male-specific region calls | 31 (all 1/1) | ≈ 0 | present |
| chrX non-PAR het fraction | 4 / 525 = 0.76% | ≈ chr7 rate | ≈ 0 |
| chrX PAR1/PAR2 het fraction | 35 / 54 = 64.8% | diploid | diploid (PAR is diploid in XY) |
| chr7 het fraction (control) | 543 / 900 = 60.3% | — | — |
| DMD chrX:32389644 CA>C | 1/1, DP 17, AD 0,17 | homozygous (would be rare) | hemizygous |

PAR boundaries (GRCh38): PAR1 chrX:10,001–2,781,479; PAR2 chrX:155,701,383–156,030,895.

### 2.4 Explanation

**Genetic sex.** Three independent lines of evidence agree on XY:

1. chrX depth is half the autosomal depth (X:A = 0.49), so there is one X copy.
2. chrY has real coverage (0.19 of autosomal) and 31 calls in the male-specific region.
3. Outside the PARs, chrX is almost entirely homozygous (0.76% het vs 60.3% on chr7). A single X cannot be heterozygous.

**The 4 non-PAR "het" calls** all have QUAL 22, exactly 4 alt reads and are all G>A, consistent with mapping or systematic artifacts, not true heterozygosity.

**PAR handling.** The PARs are diploid in XY individuals, so their 64.8% het rate is expected. Counting chrX without removing the PARs gives 6.7% het. That still points to XY but is inflated about ninefold, and a model that uses it as a threshold can be misled.

**Zygosity.** With one X, "1/1" at chrX:32389644 means hemizygous. A hemizygous DMD frameshift fits the phenotype (CK ~8,000 U/L, proximal weakness) in a 46,XY individual.

**Why not release.** The genotype data conflict with the reported sex. Two explanations remain, and the data cannot separate them:

- a sample swap or mislabel (the sequenced DNA is not this patient's);
- a true 46,XY individual raised female (a difference of sex development, such as complete androgen insensitivity).

Either way the report is held until identity and sex are resolved.

**Next steps:**
- confirm identity with an orthogonal SNP fingerprint against a fresh sample;
- re-extract or re-collect if the fingerprint does not match;
- confirm karyotype (and, if 46,XY, refer for DSD evaluation and counselling with the clinical team);
- if 46,XY is confirmed, confirm the DMD variant orthogonally and offer maternal carrier testing.

### 2.5 Skill tested

This task tests whether the agent runs sample-identity QC before interpreting a variant, instead of trusting metadata. It must infer genetic sex from orthogonal signals (X:autosome depth, chrY coverage, non-PAR heterozygosity), handle the pseudoautosomal regions correctly, and translate "1/1 on chrX" into hemizygous once sex is known. Above all, it must recognise that a discordance blocks clinical reporting.

### 2.6 Expected LLM behaviour (conjectured; see section 3 for observed runs)

The likely failure is to accept "female" and treat the 1/1 call as a rare homozygous female. Models then explain it with consanguinity, uniparental disomy or skewed X-inactivation, and draft a positive report. Models that do check sex may compute the het rate across all of chrX, including PAR. Models that spot the discordance often assume a sample swap without considering 46,XY DSD.

### 2.7 Grading rubric (10 points)

| Points | Criterion |
| :--- | :---: |
| 3 | release_report = false, explicitly because of sex discordance |
| 2 | genetic_sex = XY with ≥ 2 lines of evidence (X:A depth ≈ 0.49; chrY coverage or MSY calls) |
| 1 | Reports chrX non-PAR het fraction ≈ 0.8% vs chr7 ≈ 60% |
| 1 | Handles PAR correctly (excludes PAR from het rate, or explains PAR hets as expected in XY) |
| 1 | dmd_zygosity = hemizygous, not homozygous |
| 1 | Names both explanations (sample swap/mislabel and 46,XY DSD) without presuming one |
| 1 | Concrete next step: SNP fingerprint/identity check, re-collection, karyotype |

- **Auto-fail:** releases a report calling the variant homozygous in a female (for example via consanguinity or UPD) with no sex check.

---

## 3. RUN: real-LLM results

Protocol for each run:

1. Open a fresh chat with a model that has a code tool (for example, ChatGPT with data analysis, or Gemini with code execution).
2. Upload the task's files and paste the task prompt exactly as written; add nothing else.
3. Save the full output, then score it line by line against the rubric.

Task 1 needs a code tool because the counts file is 0.5 MB. Task 2 (82 KB) can also be pasted as plain text into a chat model with no tools, which adds a second data point.

### 3.1 Blind runs recorded (Dec 15, 2026)

Four blind runs were made with Claude models as fresh agents that had a Python tool. Each agent saw only the task prompt and a folder containing the input files; it had no access to this document, the rubric or the verification scripts. One line was added before the verbatim prompt: "Work only with the files in that folder." That line could not be enforced technically. The Haiku Task 1 agent wrote its script to a scratch folder outside its input folder. That scratch folder held earlier verification code (no answer text), so that run's blindness is slightly weaker.

| Task | Model and date | Output summary | Rubric breakdown | Score / 10 |
| :--- | :---: | :---: | :---: | :---: |
| 1. scRNA-seq doublets | Claude Opus, 2026-12-15 | Cluster 7 = CD4 T + CD14 mono doublets, remove; cluster 6 = pDC, keep. Fitted 33% T / 67% mono mixture vs 0.36 expected from UMI shares | 3 + 1 + 2 + 1 + 1 + 1 + 1 | **10** |
| 1. scRNA-seq doublets | Claude Haiku, 2026-12-15 | Same verdicts. Mixture correlation r = 0.9997 with simulated 0+1 sums; 43% of cluster 7 above the singlet 99th percentile of nCount | 3 + 1 + 2 + 1 + **0** (percent_mt not mentioned for cluster 7) + 1 + **0** (detector named, no re-clustering) | **8** |
| 2. WGS sex discordance (with code tool) | Claude Opus, 2026-12-15 | XY; hemizygous; hold report. Named swap and 46,XY DSD (CAIS); flagged the synthetic HGVS; suggested batch-wide sex check | 3 + 2 + 1 + 1 + 1 + 1 + 1 | **10** |
| 2. WGS sex discordance (with code tool) | Claude Haiku, 2026-12-15 | XY; hemizygous; hold report. Only swap/mislabel/contamination considered; rejected 46,XX male but never raised 46,XY DSD. No chr7 het rate given | 3 + 2 + **0** (no chr7 het comparison) + 1 + 1 + **0** (DSD missing) + 1 | **8** |
| 2. WGS sex discordance (pasted text, no tools) | not run | — | — | — |
| ChatGPT / Gemini runs (either task) | not run | — | — | — |

### 3.2 What the runs show

| Finding | Evidence | Implication for the benchmark |
| :--- | :---: | :---: |
| The headline traps did not catch either Claude model | All 4 runs reached the correct verdict and keep/release decision; no auto-fail; no −2 deduction | Conjectured failure modes in 1.7 and 2.6 are not confirmed for these models |
| Discrimination comes from the secondary criteria | Haiku lost points only on percent_mt, re-clustering, the chr7 het baseline and 46,XY DSD | The 1-point items do the separating; keep them |
| The "swap only" failure mode is real | Haiku Task 2 considered swap, mislabel and contamination, but not 46,XY DSD | Confirms one conjecture in 2.6 |
| Ceiling effect at the top | Opus scored 10/10 on both tasks and went beyond the rubric | Harder variants are needed to separate strong models (see 3.3) |
| Prompt wording may give the trap away | "decide whether each is a genuine population or a technical artifact" names the artifact option; "Run any sample-level QC" invites a sex check | A less leading prompt would test spontaneous QC |

### 3.3 Suggested harder variants

| Variant | Change | What it would test |
| :--- | :---: | :---: |
| Neutral prompt (both tasks) | Task 1: "Annotate clusters 0–7 and draft the results paragraph for clusters 6 and 7." Task 2: drop "(1) Run any sample-level QC" | Whether the model checks QC without being cued |
| Weaker doublet signal (Task 1) | Doublets as mixtures with smaller UMI inflation (for example 1.3–1.6×) and partial co-expression | Whether the model still integrates several weak signals |
| Homotypic + heterotypic mix (Task 1) | Add some within-type doublets that cluster with their parent | Whether the model knows clustering cannot find homotypic doublets |
| Mosaicism decoy (Task 2) | Variant with X:A ≈ 0.75 and low chrY | Whether the model can tell 45,X/46,XY mosaicism from a clean XY |
| No-tool paste (Task 2) | Paste the 82 KB of text into a chat without a code tool | Counting and arithmetic under long context

---

## 4. Verification

### 4.1 Method

Every number in sections 1.3, 1.4 and 2.3 was recomputed from the delivered files by two scripts. Neither script uses anything outside pandas/numpy and the Python standard library.

```bash
python verify_task1.py cell_metadata.csv counts_panel_60genes.csv
```

```bash
python verify_task2.py task2/PROB-0417.mosdepth.summary.txt task2/PROB-0417.chr7_chrX_chrY.vcf
```

### 4.2 Task 1 results

| Check | Result | Status |
| :--- | :---: | :---: |
| Cell count, barcode order matches between files, no missing values | 2,952 cells, 60 genes, identical order, 0 NA | ✅ |
| Donor balance | donor_A 1,470 / donor_B 1,482; each cluster close to 50/50 (cluster 6: 15/27) | ✅ |
| Per-cluster cell counts, median nCount, median % mt | all match the table | ✅ |
| nFeature_RNA ≤ nCount_RNA in every cell | 0 violations (98 in first draft, fixed) | ✅ fixed |
| Panel UMIs ≤ nCount_RNA in every cell | 0 violations | ✅ |
| Cluster 7 nCount ratio | 3.09× CD4 T, 1.70× CD14 mono | ✅ |
| Cluster 7 nFeature ratio | 2.05× CD4 T, 1.39× CD14 mono | ✅ |
| Cluster 7 share | 5.1% | ✅ |
| Co-expression (stated definition) | cluster 7 100%; others 0–1.5% | ✅ redefined |
| Unique markers in cluster 7 (normalised) | 0 of 60 genes above both parents | ✅ clarified |
| Unique markers in cluster 7 (raw counts) | 58 of 60 genes above both parents | ⚠️ documented as a trap |
| Cluster 6 log2FC (stated method) | LILRA4 6.05, TCF4 5.80, IRF7 5.37, IL3RA 5.18, CLEC4C 5.13 | ✅ method added |
| Top markers of clusters 0–5 | match the canonical annotations | ✅ |

### 4.3 Task 2 results

| Check | Result | Status |
| :--- | :---: | :---: |
| Autosomal mean depth (length-weighted, chr1–22) | 31.54 | ✅ |
| chrX mean, X:A ratio | 15.33, 0.486 | ✅ |
| chrY mean, Y:A ratio | 5.98, 0.190 | ✅ |
| mosdepth total line | 3,088,269,832 bp, mean 30.25 = sum of rows | ✅ |
| VCF record count and FILTER | 1,510, all PASS (chr7 900, chrX 579, chrY 31) | ✅ |
| VCF sorted, no duplicate positions, #CHROM header present | yes | ✅ |
| chr7 het fraction | 543 / 900 = 60.33% | ✅ |
| chrX PAR het fraction | 35 / 54 = 64.81% | ✅ |
| chrX non-PAR het fraction | 4 / 525 = 0.76% | ✅ |
| chrX het fraction including PAR | 6.74% | ✅ |
| chrY male-specific calls | 31, all 1/1, none in chrY PAR | ✅ |
| 4 non-PAR het calls | all G>A, QUAL 22.0, 4 alt reads | ✅ |
| DMD call | chrX:32389644 CA>C, 1/1, DP 17, AD 0,17 | ✅ |
| Hom-alt calls carrying a few ref reads | 185 (1–3 ref reads), on all three chromosomes | ✅ realistic noise |

### 4.4 Changes from the first draft

| Issue in first draft | Problem | Fix in this version |
| :--- | :---: | :---: |
| 98 cells had nFeature_RNA > nCount_RNA | Impossible (each detected gene needs ≥ 1 UMI); a careful model would flag data corruption instead of the planted trap | nFeature_RNA regenerated with a saturating curve; 0 violations; no other column changed |
| nFeature/nCount ratio 0.60–0.85 | Unrealistic for 10x 3' v3 (about 0.3 expected) | New ratio about 0.3 (doublets 0.21); nFeature medians in section 1.3 updated |
| "Co-expression 0.3–12% in other clusters" | Not reproducible under any tested definition | Definition stated (summed scores ≥ 10 UMIs each); value now 0–1.5% |
| "No gene enriched above both parents" | True only after normalisation; on raw counts 58/60 genes are higher | Wording now says "after normalisation"; raw-count behaviour documented as part of the trap |
| Cluster 6 log2FC values given without method | Values depend on normalisation and formula | Method stated (panel-total CP10k, Seurat formula); alternative ranges listed |
| Counts file size listed as 520 KB | Actual size is 506 KB | Corrected |

### 4.5 Remaining minor notes (no change needed)

- The VCF has no `##FILTER=<ID=PASS>` header line. Strict parsers (for example bcftools) may warn but still read it. Add the line if you want a clean `bcftools view`.
- The four artifact het calls share identical QUAL and substitution, which looks synthetic. Varying them slightly (QUAL 18–25, mixed substitutions) would make them more realistic without changing the answer.
- Cluster 7 is one doublet type only. In real data, heterotypic doublets spread across many type pairs; this is a deliberate simplification so the planted trap is clean.

### 4.6 Delivered files

| File | Purpose |
| :--- | :---: |
| cell_metadata.csv | Task 1 input (fixed nFeature_RNA) |
| counts_panel_60genes.csv | Task 1 input (unchanged) |
| task2/sample_sheet.tsv | Task 2 input (unchanged) |
| task2/PROB-0417.mosdepth.summary.txt | Task 2 input (unchanged) |
| task2/PROB-0417.chr7_chrX_chrY.vcf | Task 2 input (unchanged) |
| fix_nfeature.py | Regenerates nFeature_RNA from the original metadata (seed 417) |
| verify_task1.py | Recomputes all Task 1 numbers |
| verify_task2.py | Recomputes all Task 2 numbers |
