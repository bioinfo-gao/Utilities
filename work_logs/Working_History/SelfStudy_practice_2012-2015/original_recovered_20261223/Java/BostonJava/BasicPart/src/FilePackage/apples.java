package FilePackage;
import java.io.File;
import java.util.*;

public class apples {

	public static void main(String[] args) {
		final Formatter x;
		
		try{
			x=new Formatter("fred.txt");
			System.out.println("you create a file");
		}catch(Exception e){
			System.out.println("you got error");
		}

	}

}
