package FilePackage;
import java.io.File;

public class fileClass {

	public static void main(String[] args) {
		File x = new File("greg.txt");
		
		if(x.exists())
			System.out.println(x.getName()+ "exitst");
		else
			System.out.println("This file doesn't exitst");

	}

}
