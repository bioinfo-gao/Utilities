package cs520.hw4.part2;

import java.io.FileReader;
import java.io.BufferedReader;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.util.StringTokenizer;

public class Test {
	public static void main(String[] args)
	{
		String theFileToBeRead = "data.txt";
		FileReader fileReader = null;
		
		try {
			fileReader = new FileReader(theFileToBeRead);
		} catch (FileNotFoundException e) {
			e.printStackTrace();
		}

		BufferedReader reader = new BufferedReader(fileReader);
		String input;
		// Read one line at a time until end of file
		try {
			input = reader.readLine();
			while (input != null)
			{	processInputData(input);
				input = reader.readLine();
			}
		} catch (IOException e) {
			e.printStackTrace();
		}

		try { 
			fileReader.close();
		} catch (IOException e) {
			e.printStackTrace();
		}
	}
	
	private static void processInputData(String str)
	{
		StringTokenizer st = new StringTokenizer(str, ",");
		String name = st.nextToken();
		Student currentStudent = new Student(name);
		
		String token;
		int grade;
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework1(grade);
		
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework2(grade);
		
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework3(grade);
		
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework4(grade);
		
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework5(grade);
	
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomework6(grade);
		
		System.out.println(currentStudent);
	}
}

