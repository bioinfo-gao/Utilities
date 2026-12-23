import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.Classifier;
import weka.classifiers.Evaluation;
import weka.classifiers.bayes.NaiveBayes;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.Filter;
import weka.filters.unsupervised.attribute.Remove;
//import weka.attributeSelection.*;
import weka.filters.unsupervised.attribute.PrincipalComponents;

public class weka_filter_PCA_3_Rushdi {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source1 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-category-12-01/43_category_traini_completed.arff");	
		Instances trainingSet = source1.getDataSet();
		
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-category-12-01/test-51-s.arff");	
		Instances testSet = source2.getDataSet();
		
		trainingSet.setClassIndex(trainingSet.numAttributes()-1);
		testSet.setClassIndex(testSet.numAttributes()-1);
		/*
		PrincipalComponents pca = new PrincipalComponents();
		pca.setInputFormat(trainingSet);
		pca.setMaximumAttributeNames(100);
		Instances testSet = Filter.useFilter(testSet, pca);
		*/
		Classifier cls = new J48();
		cls.buildClassifier(trainingSet);
		 // evaluate classifier and print some statistics
		//Evaluation eval = new Evaluation(trainingSet);
		//eval.evaluateModel(cls, testSet);
		//System.out.println(eval.toSummaryString("\nResults\n======\n", false));

		
		Evaluation evaluation = new Evaluation(trainingSet);
		evaluation.evaluateModel(cls, testSet,new Object[]{ });
		System.out.println(evaluation.toSummaryString());
		
	}

}
