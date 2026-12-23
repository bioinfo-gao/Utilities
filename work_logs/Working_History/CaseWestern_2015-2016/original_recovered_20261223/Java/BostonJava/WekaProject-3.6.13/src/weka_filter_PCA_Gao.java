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

public class weka_filter_PCA_Gao {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source1 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-categroory-12-03/step-2-remove/43-traing-merge-delete.arff");	
		Instances trainingSet = source1.getDataSet();
		
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-categroory-12-03/step-2-remove/43-validation-merge-delete.arff");	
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
		
		Evaluation eval = new Evaluation(trainingSet);
		eval.evaluateModel(fc, newTrain, new Object[]{ });
		System.out.println(eval.toSummaryString("\norinicalResults\n=======\n", true));
		System.out.println(eval.fMeasure(1)+ " "+ eval.precision(1)+ " " + eval.recall(1)+ " " + eval.areaUnderROC(1) );
		System.out.println(eval.confusionMatrix().toString()); 
		System.out.println(eval.toMatrixString());
		eval.evaluateModel(fc, newtestSet, new Object[]{ });
		System.out.println(eval.toSummaryString("\nResults\n=======\n", true));
		System.out.println(eval.fMeasure(1)+ " "+ eval.precision(1)+ " " + eval.recall(1)+ " " + eval.areaUnderROC(1) );
		System.out.println(eval.confusionMatrix().toString());
		System.out.println(eval.toMatrixString());
        
	}

}
