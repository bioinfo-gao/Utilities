import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.Evaluation;
import weka.classifiers.bayes.NaiveBayes;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.Filter;
import weka.filters.unsupervised.attribute.Remove;

//import weka.attributeSelection.*;
import weka.filters.unsupervised.attribute.PrincipalComponents;

public class weka_filter_PCA_Gao_final_test {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source1 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-categroory-12-03/step-2-remove/43-traing-validation-merge-delete.arff");	
		Instances trainingSet = source1.getDataSet();
		
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-categroory-12-03/step-2-remove/43-test-merge-delete.arff");	
		Instances testSet = source2.getDataSet();
		
		trainingSet.setClassIndex(trainingSet.numAttributes()-1);
		testSet.setClassIndex(testSet.numAttributes()-1);
		
		PrincipalComponents pca = new PrincipalComponents();
		pca.setInputFormat(trainingSet);
		pca.setMaximumAttributeNames(95);
		Instances newTrain = Filter.useFilter(trainingSet, pca);
		Instances newtestSet = Filter.useFilter(testSet, pca);
		
		//the base classifier
	    NaiveBayes nB = new NaiveBayes();
		
	    //create the FilteredClassifer object
		FilteredClassifier fc = new FilteredClassifier();
		//specify filter
		fc.setFilter(pca);
		//specify base classifier
		fc.setClassifier(nB);
		//build the meta-classifier
		fc.buildClassifier(newTrain);
		
		//Instances newTrain = Filter.useFilter(train, filter);  // configures the Filter based on train instances and returns filtered instances
	    //Instances newTest = Filter.useFilter(test, filter);
		
		Evaluation eval = new Evaluation(newTrain);
		eval.evaluateModel(fc, newTrain, new Object[]{ }); // it looks the 'new Object[]{ }' is needed for new version of weka api
		System.out.println(eval.toSummaryString("\norinicalResults\n=======\n", true));
		System.out.println(eval.fMeasure(1)+ " "+ eval.precision(1)+ " " + eval.recall(1)+ " " + eval.areaUnderROC(1) );
		System.out.println(eval.toMatrixString());
		
		Evaluation eval2 = new Evaluation(newtestSet);
		eval2.evaluateModel(fc, newtestSet, new Object[]{ });
		System.out.println(eval2.toSummaryString("\nResults\n=======\n", true));
		System.out.println(eval2.fMeasure(1)+ " "+ eval2.precision(1)+ " " + eval2.recall(1)+ " " + eval2.areaUnderROC(1) ); // for the BBB positive class
		System.out.println(eval2.fMeasure(0)+" "+ eval2.precision(0) + " " + eval2.recall(0)+" " + eval2.areaUnderROC(0)); // for the No class 
		System.out.println(eval2.weightedFMeasure()+" "+ eval2.weightedPrecision() + " " + eval2.weightedRecall()+" " + eval2.weightedAreaUnderROC()); // for weighted of 2 classes
		System.out.println(eval2.toMatrixString());
        
	}

}
