grep 'Blood and lymphatic system disorders' mdhier.asc > SOC/1_Blood_and_lymphatic_.txt
grep 'Cardiac disorders' mdhier.asc > SOC/2_Cardiac.txt
grep 'Congenital, Familial and Genetic Disorders' mdhier.asc > SOC/3_Congenital_Genetic.txt
grep 'Ear and Labyrinth Disorders' mdhier.asc > SOC/4_Ear_and_Labyrinth.txt
grep 'Endocrine Disorders' mdhier.asc > SOC/5_Endocrine.txt
grep 'Eye Disorders' mdhier.asc > SOC/6_Eye.txt
grep 'Gastrointestinal Disorders' mdhier.asc > SOC/7_Gastrointestinal.txt
grep 'General Disorders and Administration Site Conditions' mdhier.asc > SOC/8_General_and_Administration_Site_Conditions.txt
grep 'Hepatobiliary Disorders' mdhier.asc > SOC/9_Hepatobiliary.txt
grep 'Immune System Disorders' mdhier.asc > SOC/10_Immune.txt
grep 'Infections and Infestations' mdhier.asc > SOC/11_Infections_Infestations.txt
grep 'Injury, Poisoning and Procedural Complications' mdhier.asc > SOC/12_Injury_Poisoning_Procedural_Complications.txt
grep 'Investigations' mdhier.asc > SOC/13_Investigations.txt
grep 'Metabolism and Nutrition Disorders' mdhier.asc > SOC/14_Metabolism_Nutrition.txt
grep 'Musculoskeletal and connective tissue disorders' mdhier.asc > SOC/15_Musculoskeletal_connective_tissue.txt
grep 'Neoplasms Benign and Malignant (Incl Cysts and Polyps)' mdhier.asc > SOC/16_Neoplasms.txt
grep 'Nervous System Disorders' mdhier.asc > SOC/17_Nervous.txt
grep 'Pregnancy, Puerperium and Perinatal Conditions' mdhier.asc > SOC/18_Pregnancy_Perinatal.txt
grep 'Psychiatric Disorders' mdhier.asc > SOC/19_Psychiatric.txt
grep 'Renal and Urinary Disorders' mdhier.asc > SOC/20_Urinary.txt
grep 'Reproductive System and Breast Disorders' mdhier.asc > SOC/21_Reproductive_Breast.txt
grep 'Respiratory, Thoracic and Mediastinal Disorders' mdhier.asc > SOC/22_Respiratory.txt
grep 'Skin and subcutaneous Tissue Disorders' mdhier.asc > SOC/23_Skin.txt
grep 'Social Circumstances' mdhier.asc > SOC/24_Social.txt
grep 'Surgical and Medical Procedures' mdhier.asc > SOC/25_Surgical.txt
grep 'Vascular Disorders' mdhier.asc > SOC/26_Vascular.txt
 
cut -d '$' -f 5,7 Pyschiatic.txt > Pyschiatic_2_columes.txt
cut -d '$' -f 5,7 Nervous.txt > Nervous_2_columes.txt
