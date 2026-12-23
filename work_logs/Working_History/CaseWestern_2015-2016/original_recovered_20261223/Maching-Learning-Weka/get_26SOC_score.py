import re

def main():
    
    SOC_list=['Blood and lymphatic system disorders',\
              'Cardiac disorders',\
              'Congenital, Familial and Genetic Disorders',\
              'Ear and Labyrinth Disorders',\
              'Endocrine Disorders',\
              'Eye Disorders',\
              'Gastrointestinal Disorders',\
              'General Disorders and Administration Site Conditions',\
              'Hepatobiliary Disorders',\
              'Immune System Disorders',\
              'Infections and Infestations',\
              'Injury, Poisoning and Procedural Complications',\
              'Investigations',\
              'Metabolism and Nutrition Disorders',\
              'Musculoskeletal and Connective Tissue Disorders',\
              'Neoplasms Benign and Malignant (Incl Cysts and Polyps)',\
              'Nervous System Disorders',\
              'Pregnancy, Puerperium and Perinatal Conditions',\
              'Psychiatric Disorders',\
              'Renal and Urinary Disorders',\
              'Reproductive System and Breast Disorders',\
              'Respiratory, Thoracic and Mediastinal Disorders',\
              'Skin and subcutaneous Tissue Disorders',\
              'Social Circumstances',\
              'Surgical and Medical Procedures',\
              'Vascular Disorders']

    SOC_list_Count=len(SOC_list) 
    #sourcefile = open('The_SOC_SMO_model_info.txt') # source file containing all fastq data 
    sourcefile = open('The_SOC_SMO_model_info_Doniger_data_working.txt') # source file containing all fastq data 
    lines=sourcefile.readlines()
    total_lines=len(lines)
    sourcefile.close()
    Accumulated_Score_of_SOC_item=[0]*len(SOC_list)
    
    
    for i in range(0,total_lines):
        line=lines[i].strip().strip('+')
        line=line.strip()
        #print(items[0])
        for k in range(0,SOC_list_Count):
            if re.search(SOC_list[k], line, re.IGNORECASE):
                items=line.split(' ')
                #print(SOC_list[k] + str(items[0]))
                try:
                    Accumulated_Score_of_SOC_item[k] += float(items[0])
                    break
                except:
                    print(items[0])
                    
    for k in range(0,SOC_list_Count):
        print(SOC_list[k] + ' : ' + str(Accumulated_Score_of_SOC_item[k]/1000.0))	
                
if __name__ == "__main__": main()
