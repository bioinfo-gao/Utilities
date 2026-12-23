

import weka.core.Instances;
import weka.core.converters.ArffSaver;
import weka.core.converters.CSVLoader;
import java.io.File;

public class CSV2Arff {
	
	public static void main(String[] args) throws Exception {
		//load CSV
		CSVLoader loader = new CSVLoader();
		//loader.setSource(new File ("/home/gao/Downloads/weka-3-6-13/data/iris.arff"));
		loader.setSource(new File ("/home/gao/Downloads/weka-3-6-13/Gao-bak/drugSideEffects_count_trainig_2.csv"));
		Instances data = loader.getDataSet();
		
		//save ARFF
		ArffSaver saver = new ArffSaver();
		saver.setInstances(data);
		saver.setFile(new File("/home/gao/Downloads/weka-3-6-13/data/Backup/iris.arff"));
		saver.writeBatch();
	}

}
