import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ArffSaver;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.Evaluation;
import weka.classifiers.functions.SMO;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.Filter;
import weka.filters.unsupervised.attribute.Remove;
import weka.filters.unsupervised.attribute.Standardize;

//import weka.attributeSelection.*;
import weka.filters.unsupervised.attribute.PrincipalComponents;

public class Weka_filter_standardize_SMO {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/STD/train.arff");	
		Instances trainingSet = source2.getDataSet();
		
		DataSource source3 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/STD/validation.arff");	
		Instances validationSet= source3.getDataSet();
		
		trainingSet.setClassIndex(trainingSet.numAttributes()-1);
		validationSet.setClassIndex(trainingSet.numAttributes()-1);
		
		//the base classifier
	    SMO smo = new SMO();
		smo.buildClassifier(trainingSet);
		System.out.println(smo.getCapabilities().toString());
		
		Evaluation eval = new Evaluation(trainingSet);
		eval.evaluateModel(smo, trainingSet, new Object[]{ }); // it looks the 'new Object[]{ }' is needed for new version of weka api
		System.out.println(eval.toSummaryString("\norinicalResults\n=======\n", true));
		System.out.println(eval.fMeasure(1)+ " "+ eval.precision(1)+ " " + eval.recall(1)+ " " + eval.areaUnderROC(1) );
		System.out.println(eval.toMatrixString());
		
		Evaluation eval2 = new Evaluation(validationSet);
		eval2.evaluateModel(smo, validationSet, new Object[]{ });
		System.out.println(eval2.toSummaryString("\nResults\n=======\n", true));
		System.out.println(eval2.fMeasure(1)+ " "+ eval2.precision(1)+ " " + eval2.recall(1)+ " " + eval2.areaUnderROC(1) ); // for the BBB positive class
		System.out.println(eval2.fMeasure(0)+" "+ eval2.precision(0) + " " + eval2.recall(0)+" " + eval2.areaUnderROC(0)); // for the No class 
		System.out.println(eval2.weightedFMeasure()+" "+ eval2.weightedPrecision() + " " + eval2.weightedRecall()+" " + eval2.weightedAreaUnderROC()); // for weighted of 2 classes
		System.out.println(eval2.toMatrixString());
        
	}

}
