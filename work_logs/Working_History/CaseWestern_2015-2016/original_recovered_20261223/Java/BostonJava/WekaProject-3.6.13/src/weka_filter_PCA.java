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

public class weka_filter_PCA {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source1 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-category-12-01/43_category_traini_completed.arff");	
		Instances trainingSet = source1.getDataSet();
		
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/43-category-12-01/test-51-s.arff");	
		Instances testSet = source2.getDataSet();
		
		trainingSet.setClassIndex(trainingSet.numAttributes()-1);
		testSet.setClassIndex(testSet.numAttributes()-1);
		
		PrincipalComponents pca = new PrincipalComponents();
		pca.setInputFormat(trainingSet);
		pca.setMaximumAttributeNames(100);
		testSet = Filter.useFilter(testSet, pca);
		
		//System.out.println(testSet);

		//the base classifier
	    NaiveBayes nB = new NaiveBayes();
		
	    //create the FilteredClassifer object
		FilteredClassifier fc = new FilteredClassifier();
		//specify filter
		fc.setFilter(pca);
		//specify base classifier
		fc.setClassifier(nB);
		//build the meta-classifier
		fc.buildClassifier(trainingSet);
		
		Evaluation eval = new Evaluation(trainingSet);
		//eval.crossValidateModel(nB, train, 10, new Random(1));
		eval.crossValidateModel(fc, trainingSet, 10, new Random(1), new Object[]{ });
		
		System.out.println(eval.toSummaryString("\nResults\n=======\n", true));
		System.out.println(eval.fMeasure(1)+ " "+ eval.precision(1)+ " " + eval.recall(1));

		//eval.crossValidateModel(nB, trainingSet, 10, new Random(1), new Object[]{ });
		eval.evaluateModel(fc, testSet, new Object[]{ });
		//System.out.println(test.toSummaryString("\nResults\n=======\n", true));
		//System.out.println(test.fMeasure(1)+ " "+ test.precision(1)+ " " + test.recall(1)+ " " + test.areaUnderROC(1) );
        //*/
	}

}
