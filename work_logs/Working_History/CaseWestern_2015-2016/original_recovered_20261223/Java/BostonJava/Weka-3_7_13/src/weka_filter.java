import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Random;

import weka.core.Instances;
import weka.core.converters.ConverterUtils.DataSource;
import weka.classifiers.meta.FilteredClassifier;
import weka.classifiers.trees.J48;
import weka.filters.unsupervised.attribute.Remove;


public class weka_filter {

	public static void main(String[] args) throws Exception {
		//load dataset
		DataSource source = new DataSource("/home/gao/Downloads/weka-3-6-13/data/iris.2D.arff");	
		Instances dataset = source.getDataSet();
		dataset.setClassIndex(dataset.numAttributes()-1);
		
		//the base classifier
		J48 tree = new J48();
		//the filter
		Remove remove = new Remove();
		//remove.setAttributeIndices("1");
		String[] opts = new String[]{"-R","1"};
		//set the filter options
		remove.setOptions(opts);
		
		//create the FilteredClassifer object
		FilteredClassifier fc = new FilteredClassifier();
		//specify filter
		fc.setFilter(remove);
		//specify base classifier
		fc.setClassifier(tree);
		//build the meta-classifier
		fc.buildClassifier(dataset);
		
		System.out.println(tree.graph());

	}

}
