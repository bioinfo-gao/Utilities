package cs565.hw2;
import java.util.*;


public class Test {	
	
	public static void main(String[] args){
		//produce instances of Arraylist<Integer> for random grades 
		produceRandomGrades<Integer> g1 = new produceRandomGrades();
		produceRandomGrades<Integer> g2 = new produceRandomGrades();
		//initiate the Students with ArralyList<Integer> grades 
		ArrayList<Integer> b=g1.randomInt();
		Student<String, ArrayList<Integer>> t1 = new Student<String, ArrayList<Integer>>("Peter", b);
	    Student<String, ArrayList<Integer>> t2 = new Student<String, ArrayList<Integer>>("TestA", g2.randomInt());	
	    //produce instances of Arraylist<Double> for random grades 
	    produceRandomGrades<Double> g3 = new produceRandomGrades();
		produceRandomGrades<Double> g4 = new produceRandomGrades();
		//initiate the Students with ArralyList<Double> grades
		Student<String, ArrayList<Double>> t3 = new Student<String, ArrayList<Double>>("Alice", g3.randomDou());
	    Student<String, ArrayList<Double>> t4 = new Student<String, ArrayList<Double>>("Bob", g4.randomDou());	
		
	    //create ArrayList for student
	    ArrayList<Student> studentList = new ArrayList<Student>();
	    //create HasMap for student
		HashMap<String, Student> studentMap = new HashMap<String, Student>();
		
		//add student to studentList
		studentList.add(t1);
		studentList.add(t2);
		studentList.add(t3);
		studentList.add(t4);
		//add student to studenMap with name as key
	    studentMap.put(t1.getName(),t1);	
		studentMap.put(t2.getName(),t2);
	    studentMap.put(t3.getName(),t3);
	    studentMap.put(t4.getName(),t4);

	    // get the listIterator in the forward direction
		ListIterator<Student> itr = studentList.listIterator();
 		System.out.println("Iterating over the student list...");
 		while (itr.hasNext()) {
 				Student nextElement = itr.next();
 				System.out.println(nextElement);
 			}
 			System.out.println();
	 	
 		// Access the keys and Iterate over the keys of the HashMap
	 	Set<String> namekey= studentMap.keySet();
	 	System.out.println("Iterating over the student map...");
	 	Iterator<String> itr2 = namekey.iterator();
	 	while (itr2.hasNext()) 	{
	 		    Object key= itr2.next();
	 			Object value =  studentMap.get(key);
	 			System.out.printf("%s\n",value);
	 		} 
	  }
}	 