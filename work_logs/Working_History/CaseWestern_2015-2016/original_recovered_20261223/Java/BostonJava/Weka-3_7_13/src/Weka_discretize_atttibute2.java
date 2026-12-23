import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ArffSaver;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.Filter;
import weka.filters.unsupervised.attribute.Remove;
import weka.filters.unsupervised.attribute.Discretize;

public class Weka_discretize_atttibute2 {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source = new DataSource("/home/gao/Downloads/weka-3-7-13/data/diabetes.arff");	
		Instances dataset = source.getDataSet();

		String[] opts = new String[5];
		opts[0]="-B";
		opts[1]="4";
		opts[2]="-R";
		opts[3]="1-2";
		opts[4]="-V";
		//set the filter options
		Discretize discre = new Discretize();
		discre.setOptions(opts);
		discre.setInputFormat(dataset);
		Instances newData= Filter.useFilter(dataset, discre);
		
		ArffSaver saver = new ArffSaver();
		saver.setInstances(newData);
		saver.setFile(new File("/home/gao/Downloads/weka-3-7-13/data/Back-learning-material/diabetes2.arff"));
		saver.writeBatch();

	}

}
