import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ArffSaver;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.Evaluation;
import weka.classifiers.bayes.NaiveBayes;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.Filter;
import weka.filters.unsupervised.attribute.Remove;
import weka.filters.unsupervised.attribute.Standardize;

//import weka.attributeSelection.*;
import weka.filters.unsupervised.attribute.PrincipalComponents;

public class Weka_filter_standardize_test {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source1 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/total-data-for-DM.arff");	
		Instances totalSet = source1.getDataSet();
		
		DataSource source2 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/total-data-for-DM-training.arff");	
		Instances trainingSet = source2.getDataSet();
		
		DataSource source3 = new DataSource("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/total-data-for-DM-validation.arff");	
		Instances validationSet= source3.getDataSet();
		
		totalSet.setClassIndex(totalSet.numAttributes()-1);
		trainingSet.setClassIndex(trainingSet.numAttributes()-1);
		validationSet.setClassIndex(trainingSet.numAttributes()-1);
		
		//PrincipalComponents std_form = new PrincipalComponents();
		Standardize std_form = new Standardize();
		std_form.setInputFormat(totalSet);
		Instances newTotal = Filter.useFilter(totalSet, std_form);
		Instances newTrain = Filter.useFilter(trainingSet, std_form);
		Instances newValidation = Filter.useFilter(validationSet, std_form);
		
		ArffSaver saver1 = new ArffSaver();
		saver1.setInstances(newTotal);
		saver1.setFile(new File("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/STD/total.arff"));
		saver1.writeBatch();
		
		ArffSaver saver2 = new ArffSaver();
		saver2.setInstances(newTrain);
		saver2.setFile(new File("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/STD/train.arff"));
		saver2.writeBatch();
		
		ArffSaver saver3 = new ArffSaver();
		saver3.setInstances(newValidation);
		saver3.setFile(new File("/home/gao/Downloads/weka-3-6-13/Gao-data/02-01-chem/STD/validation.arff"));
		saver3.writeBatch();
        
	}

}
