package FilePackage;
import java.io.*;
import java.lang.*;
import java.util.*;

public class creatingFile {

//	public static void main(String[] args) {
		private Formatter x;
		
		public void openFile(){
		
			try{
				x=new Formatter("chinese.txt");
				System.out.println("you create a file");
			}catch(Exception e){
				System.out.println("you got error");
			}
		}
		
		public void addRecords(){
			x.format("%s %s %s","20", "bucky", "roberts"); 
		}
		
		public void closeFile(){
			x.close();
		}

	}




