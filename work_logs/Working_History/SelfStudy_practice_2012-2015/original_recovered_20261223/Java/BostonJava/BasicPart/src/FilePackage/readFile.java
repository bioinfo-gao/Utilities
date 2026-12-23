package FilePackage;
import java.io.*;
import java.util.*;

public class readFile {

		private Scanner x;
		
		public void openFile(){
		
			try{
				x=new Scanner(new File("chinese.txt"));
				System.out.println("you create a file");
			}catch(Exception e){
				System.out.println("could not find the file");
			}
		}
		
		public void readRecords(){
			while(x.hasNext()){
				String a = x.next();
				String b = x.next();
				String c = x.next();
				
				System.out.printf("%s %s %s \n",a, b,c);
				
			}
		}
		
		public void closeFile(){
			x.close();
		}

	}




