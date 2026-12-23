import re

def main():
    
    SOC_list=['I-Blood and lymphatic system disorders',\
              'I-Cardiac disorders',\
              'I-Congenital, Familial and Genetic Disorders',\
              'I-Ear and Labyrinth Disorders',\
              'I-Endocrine Disorders',\
              'I-Eye Disorders',\
              'I-Gastrointestinal Disorders',\
              'I-General Disorders and Administration Site Conditions',\
              'I-Hepatobiliary Disorders',\
              'I-Immune System Disorders',\
              'I-Infections and Infestations',\
              'I-Injury, Poisoning and Procedural Complications',\
              'I-Investigations',\
              'I-Metabolism and Nutrition Disorders',\
              'I-Musculoskeletal and Connective Tissue Disorders',\
              'I-Neoplasms Benign and Malignant (Incl Cysts and Polyps)',\
              'I-Nervous System Disorders',\
              'I-Pregnancy, Puerperium and Perinatal Conditions',\
              'I-Psychiatric Disorders',\
              'I-Renal and Urinary Disorders',\
              'I-Reproductive System and Breast Disorders',\
              'I-Respiratory, Thoracic and Mediastinal Disorders',\
              'I-Skin and subcutaneous Tissue Disorders',\
              'I-Social Circumstances',\
              'I-Surgical and Medical Procedures',\
              'I-Vascular Disorders']

    SOC_list_Count=len(SOC_list) 
    sourcefile = open('Zhen-SMO-inication_SOC_info.txt') # source file containing all fastq data 
    #sourcefile = open('Doniger_IndicationSOC_info.txt') # source file containing all fastq data 
    lines=sourcefile.readlines()
    total_lines=len(lines)
    sourcefile.close()
    Accumulated_Score_of_SOC_item=[0]*len(SOC_list)
    
    for i in range(0,total_lines):
        line=lines[i].strip().strip('+')
        line=line.strip()
        #print(items[0])
        for k in range(0,SOC_list_Count):
            if re.search('\s'+SOC_list[k], line, re.IGNORECASE):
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
