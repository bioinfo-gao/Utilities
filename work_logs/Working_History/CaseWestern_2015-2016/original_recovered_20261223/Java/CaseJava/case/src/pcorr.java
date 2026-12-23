import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

import org.apache.commons.math3.stat.correlation.PearsonsCorrelation;


public class pcorr {
	
	static public void main(String[] args) throws NumberFormatException, IOException{
		double[] x=pcorr.read_file("soc-17.txt");
		double[] y=pcorr.read_file("soc-19.txt");
		corr(x,y);
	}
	
	static public double[] read_file(String file) throws NumberFormatException, IOException{
		double[] x=new double[253];
		BufferedReader r=new BufferedReader(new FileReader(file));
		String line;
		int cnt=0;
		while((line=r.readLine())!=null){
			double num=Double.parseDouble(line);
			x[cnt]=num;
			cnt++;
		}
		r.close();
		
		return x;
	}
	
	static public void corr(double[] x, double[] y){
		PearsonsCorrelation p=new PearsonsCorrelation();
		double pc=p.correlation(x,y);
		System.out.println(pc);
	}

}
