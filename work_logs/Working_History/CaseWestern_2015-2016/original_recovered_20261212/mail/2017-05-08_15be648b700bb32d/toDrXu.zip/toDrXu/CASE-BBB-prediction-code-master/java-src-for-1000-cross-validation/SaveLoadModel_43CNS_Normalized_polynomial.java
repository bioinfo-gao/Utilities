import weka.filters.unsupervised.instance.Resample;
import weka.core.Instances;
import weka.core.converters.ConverterUtils.DataSource;
import weka.filters.Filter;
import weka.classifiers.Evaluation;
import weka.classifiers.functions.SMO;
//import org.apache.commons.math3.stat.inference.TestUtils.*;
import java.io.*;
import java.text.DecimalFormat;
import org.apache.commons.math3.stat.StatUtils;
//import org.apache.commons.math3.stat.descriptive.DescriptiveStatistics;
import org.apache.commons.math3.util.FastMath;

public class SaveLoadModel_43CNS_Normalized_polynomial {

	public static void main(String args[]) throws Exception{
		DecimalFormat f = new DecimalFormat("##.000");
	    Evaluation eval1[] = new Evaluation[1000] ;
	    Evaluation eval2[] = new Evaluation[1000];
	    
		for(int num=0; num< 1000; num++){
			
			// Load data  
			DataSource source = new DataSource("D:/Dropbox/Machine-Learning-Weka-1610/03-20-4-set-training-2set-validation/2003-2006-2005-2004-logB-drug_CID-without-2015Hao-CNS.csv");
			Instances data = source.getDataSet();
			//Instances inst = getInputFormat();
			
			if (data.classIndex() == -1)   data.setClassIndex(data.numAttributes() - 1);

			Resample filter = new Resample();
	        filter.setRandomSeed(num);
	        filter.setInvertSelection(false);
	        filter.setSampleSizePercent(70);
	        filter.setInputFormat(data);
			// apply filter for test data here
	        Instances trainDataset = Filter.useFilter(data, filter);
			
			//  prepare and apply filter for training data here
			filter.setInvertSelection(true);     // invert the selection to get other data 
			Instances testDataset = Filter.useFilter(data, filter);

			SMO smo = new SMO();
			smo.setOptions(weka.core.Utils.splitOptions("-C 1.0 -L 0.0010 -P 1.0E-12 -N 0 -V -1 -W 1 -K \"weka.classifiers.functions.supportVector.NormalizedPolyKernel -C 250007 -E 2.0\""));
			smo.buildClassifier(trainDataset);
			System.out.println(smo);
			weka.core.SerializationHelper.write("320-4-train-CNS_Norm_Poly"+ num +".model", smo);
			
			eval1[num] = new Evaluation(trainDataset);
			eval1[num].evaluateModel(smo,trainDataset);
			
			SMO smo2 = (SMO) weka.core.SerializationHelper.read("320-4-train-CNS_Norm_Poly"+ num +".model");
			testDataset.setClassIndex(testDataset.numAttributes()-1);
			
			eval2[num] = new Evaluation(testDataset);
			eval2[num].evaluateModel(smo2,testDataset);
			
		}
		
		double[] Train_Accuracy_160304_Zhen_43CNS_Norm_Poly = new double[1000];  
		double[] Train_AUC_160304_Zhen_43CNS_Norm_Poly = new double[1000]; 
		double[] Train_fMeasure_160304_Zhen_43CNS_Norm_Poly = new double[1000]; 
		double[] Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos = new double[1000]; 
		double[] Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg = new double[1000]; 
		
		double[] Test_Accuracy_160304_Zhen_43CNS_Norm_Poly = new double[1000];  
		double[] Test_AUC_160304_Zhen_43CNS_Norm_Poly = new double[1000]; 
		double[] Test_fMeasure_160304_Zhen_43CNS_Norm_Poly = new double[1000]; 
		double[] Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos = new double[1000]; 
		double[] Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg = new double[1000]; 
		
		for(int num=0; num< 1000; num++){
			Train_Accuracy_160304_Zhen_43CNS_Norm_Poly[num]= 1-eval1[num].errorRate();
			Train_AUC_160304_Zhen_43CNS_Norm_Poly[num]=eval1[num].areaUnderROC(1);
			
			Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos[num]= eval1[num].fMeasure(1);
			Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg[num]= eval1[num].fMeasure(0);
			Train_fMeasure_160304_Zhen_43CNS_Norm_Poly[num]= eval1[num].weightedFMeasure();
			
			Test_Accuracy_160304_Zhen_43CNS_Norm_Poly[num]= 1-eval2[num].errorRate();
			Test_AUC_160304_Zhen_43CNS_Norm_Poly[num]=eval2[num].areaUnderROC(1);
			
			Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos[num]= eval2[num].fMeasure(1);
			Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg[num]= eval2[num].fMeasure(0);
			Test_fMeasure_160304_Zhen_43CNS_Norm_Poly[num]= eval2[num].weightedFMeasure();
			
		}
		double Train_Accuracy_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Train_Accuracy_160304_Zhen_43CNS_Norm_Poly);
		double Train_Accuracy_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Train_Accuracy_160304_Zhen_43CNS_Norm_Poly));
		double Train_AUC_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Train_AUC_160304_Zhen_43CNS_Norm_Poly);
		double Train_AUC_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Train_AUC_160304_Zhen_43CNS_Norm_Poly));
		
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_mean = StatUtils.mean(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos);
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_std = FastMath.sqrt(StatUtils.variance(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos));
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_mean = StatUtils.mean(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg);
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_std = FastMath.sqrt(StatUtils.variance(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg));
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly);
		double Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly));
		
		double Test_Accuracy_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Test_Accuracy_160304_Zhen_43CNS_Norm_Poly);
		double Test_Accuracy_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Test_Accuracy_160304_Zhen_43CNS_Norm_Poly));
		double Test_AUC_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Test_AUC_160304_Zhen_43CNS_Norm_Poly);
		double Test_AUC_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Test_AUC_160304_Zhen_43CNS_Norm_Poly));
		
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_mean = StatUtils.mean(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos);
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_std = FastMath.sqrt(StatUtils.variance(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos));
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_mean = StatUtils.mean(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg);
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_std = FastMath.sqrt(StatUtils.variance(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg));
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_mean = StatUtils.mean(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly);
		double Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_std = FastMath.sqrt(StatUtils.variance(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly));
		
		write("Test_Accuracy_160304_Zhen_43CNS_Norm_Poly.txt", Test_Accuracy_160304_Zhen_43CNS_Norm_Poly);
		write("Test_AUC_160304_Zhen_43CNS_Norm_Poly.txt", Test_AUC_160304_Zhen_43CNS_Norm_Poly);
		
		System.out.println("Train Accuracy Mean:  "+ f.format(Train_Accuracy_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Train Accuracy STD:  "+ f.format(Train_Accuracy_160304_Zhen_43CNS_Norm_Poly_std));
		System.out.println("Train AUC Mean:  "+ f.format(Train_AUC_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Train AUC STD:  "+ f.format(Train_AUC_160304_Zhen_43CNS_Norm_Poly_std));
		
		System.out.println("Train fMeasure Pos Mean:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_mean));
		System.out.println("Train fMeaure Pos STD:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_std));
		System.out.println("Train fMeasure Neg Mean:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_mean));
		System.out.println("Train fMeaure Neg STD:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_std));
		System.out.println("Train fMeasure Mean:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Train fMeaure STD:  "+ f.format(Train_fMeasure_160304_Zhen_43CNS_Norm_Poly_std));
		
		System.out.println();
		
		System.out.println("Test Accuracy Mean:  "+ f.format(Test_Accuracy_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Test Accuracy STD:  "+ f.format(Test_Accuracy_160304_Zhen_43CNS_Norm_Poly_std));
		System.out.println("Test AUC Mean:  "+ f.format(Test_AUC_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Test AUC STD:  "+ f.format(Test_AUC_160304_Zhen_43CNS_Norm_Poly_std));
		
		System.out.println("Test fMeasure Pos Mean:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_mean));
		System.out.println("Test fMeaure Pos STD:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Pos_std));
		System.out.println("Test fMeasure Neg Mean:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_mean));
		System.out.println("Test fMeaure Neg STD:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_Neg_std));
		System.out.println("Test fMeasure Mean:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_mean));
		System.out.println("Test fMeaure STD:  "+ f.format(Test_fMeasure_160304_Zhen_43CNS_Norm_Poly_std));
		
	}
	
	public static void write (String filename, double[] x) throws IOException{
			  BufferedWriter outputWriter = null;
			  outputWriter = new BufferedWriter(new FileWriter(filename));
			  for (int i = 0; i < x.length; i++) {
			    outputWriter.write(Double.toString(x[i]));
			    outputWriter.newLine();
			  }
			  outputWriter.flush();  
			  outputWriter.close();  
	}
	
}
