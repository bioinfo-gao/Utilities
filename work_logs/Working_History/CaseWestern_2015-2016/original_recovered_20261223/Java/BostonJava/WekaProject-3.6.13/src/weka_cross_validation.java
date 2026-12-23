import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Random;

import weka.classifiers.Classifier;
import weka.classifiers.Evaluation;
import weka.classifiers.bayes.*;
import weka.core.Instances;

public class weka_cross_validation {

	public static void main(String[] args) throws Exception {
		
		BufferedReader breader = null;
		//breader = new BufferedReader(new FileReader("/home/gao/Downloads/weka-3-6-13/Gao-data/43-category-12-01/43_category_instancesi_completed.arff"));
		breader = new BufferedReader(new FileReader("/home/gao/Downloads/weka-3-6-13/data/iris.2D.arff"));	
		
		Instances instances = new Instances(breader);
		instances.setClassIndex(instances.numAttributes()-1);
		
		breader.close();
		
		double precision = 0;
		double recall = 0;
		double fmeasure = 0;
		double error = 0;
		
		int size = instances.numInstances()/10; //size of each fraction(fold), NOT the whole dataset
		int begin =0;
		int end = size -1;
		
		for(int i=1; i<=10; i++){
			System.out.println("Iteration: " + i);
			Instances trainingInstances = new Instances(instances); //include all instances in training set but remove the test subset in the following step
			Instances testInstances = new Instances(instances, begin,(end-begin));
			for(int j=1; j<=10; j++){
				trainingInstances.delete(begin); //remove the subset in the test subgroup
			}
				
			//NaiveBayes tree = new NaiveBayes();
			Classifier tree = new NaiveBayes();
			tree.buildClassifier(trainingInstances);
			Evaluation eval = new Evaluation(testInstances);
			eval.evaluateModel(tree,testInstances);
			
			System.out.println("P: + "+eval.precision(1));
			System.out.println("R: + "+eval.recall(1));
			System.out.println("F: + "+eval.fMeasure(1));
			System.out.println("E: + "+eval.errorRate());
	
			precision += eval.precision(1);
			recall += eval.recall(1);
			fmeasure += eval.fMeasure(1);
			error += eval.errorRate();
			
			//update
			begin = end +1;
			end += size;
			if(i==(9)){
				end=instances.numInstances();
			}
	    }
		
		System.out.println("Precision: + "+precision/10.0);
		System.out.println("Recall: + "+recall/10.0);
		System.out.println("Fmearure: + "+fmeasure/10.0);
		System.out.println("ErrorRate: + "+error/10.0);
	}	
}
