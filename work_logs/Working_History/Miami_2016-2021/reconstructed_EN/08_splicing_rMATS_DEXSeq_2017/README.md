# Peng Zhang splicing project (2017-07, assigned to ZG by Ban) -- work steps only, no code

Evidence: email 17e2e683fbf6f22b (E1, body read). Code and result files not found.

| Step | Content (as described in the email) | Tool if redone today |
| :--- | :---: | :---: |
| 1 | Organize existing rMATS + DEXSeq results: 185 genes from the 2015 batch; 95 genes from 2016+2017 combined | rMATS 4.x `--b1/--b2`; DEXSeq `DEXSeqDataSetFromHTSeq` |
| 2 | Summarize into 5 splicing event types (SE, RI, MXE, A5SS, A3SS) | rMATS part of Biogen `02_make_master_table.R` |
| 3 | DEXSeq plots (exon usage) | `plotDEXSeq(res, gene, fitExpToVar="condition", displayTranscripts=TRUE)` |
| 4 | Take event sequences and run MEME for motifs | `bedtools getfasta -s` + `06_motif_MEME_FIMO/01_meme_fimo.sh` one level up |

Related paper: PathwaySplice (Yan et al., Bioinformatics 2018; ZG third author) -- the methodology is that group's work; ZG's role is one of the authors.
