package cs520.hw5;
import java.io.*;
import java.util.*;

public class Test {
	public static void main(String[] args)
	{
	ArrayList<Student> studentList = new ArrayList<Student>();
	HashMap<String, Student> studentMap = new HashMap<String, Student>();
		
	// read the file data.txt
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
			System.out.println("Input file processing...");
			while (input != null)
			{	
			Student currentStudent = processInputData(input);
			studentList.add(currentStudent);
			studentMap.put(currentStudent.getName(),currentStudent);
			input = reader.readLine();
			}
			System.out.println();
		} catch (IOException e) {
			e.printStackTrace();
		}
		try { 
			fileReader.close();
		} catch (IOException e) {
			e.printStackTrace();
		}
	
	// get the listIterator in the forward direction
		ListIterator<Student> itr2 = studentList.listIterator();
		System.out.println("Iterating over the student list...");
		while (itr2.hasNext())
			{
				Student nextElement = itr2.next();
				System.out.println(nextElement);
			}
			System.out.println();

	// Access the keys and Iterate over the keys of the HashMap
	Set<String> namekey= studentMap.keySet();
	System.out.println("Iterating over the student map...");
		Iterator<String> itr = namekey.iterator();
		while (itr.hasNext())
		{
		    Object key= itr.next();
			Object value = studentMap.get(key);
			System.out.printf("%s\n",value);
		}
}
		
	public static Student processInputData(String str)
	{
		StringTokenizer st = new StringTokenizer(str, ",");
		String name = st.nextToken();
		Student currentStudent = new Student(name);
		int counter=0,grade;
		while(st.hasMoreTokens())
		{
		String token;
		token = st.nextToken();
		grade = Integer.parseInt(token);
		currentStudent.setHomeworkGrade(counter, grade);
		counter++;
		}
		System.out.println(currentStudent);
		return currentStudent;
	}
}

