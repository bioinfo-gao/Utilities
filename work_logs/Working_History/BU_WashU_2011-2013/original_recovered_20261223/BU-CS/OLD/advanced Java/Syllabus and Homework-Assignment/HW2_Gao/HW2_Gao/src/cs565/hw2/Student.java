package cs565.hw2;
import java.util.ArrayList;
import java.util.Collection;
public class Student<T1,T2>{
	private T1 name;
	private ArrayList<T2> grades; 
	private double totalpoints;
	private double average;
	// Constructor
	public Student(T1 name, T2 grade)	{
		this.name = name;
		addGrades(grade);
	}
	// get and set name
	public T1 getName()	{
	    return name;
	}
	public void setName(T1 value){ 
	    name = value;   
	}
	// get and set grades
	@SuppressWarnings("unchecked")
	public void addGrades(T2 grade) {
        grades = (ArrayList<T2>) new ArrayList<Number>();
    	grades.addAll((Collection<? extends T2>) grade);
	}
	public T2 getGrades(T2 grade) {
		return grade;
	}
    // return the average homework grade
	public double computeAverage() 
	{	
		totalpoints=0;
	    average=0;
		for (T2 element : grades){
			totalpoints += Double.parseDouble(element.toString());
		}
		average=((totalpoints)/grades.size());	
		return average;
	}
	// the toString method for printing
	public String toString()
	{
		return String.format("%s's average grade is %4.2f", name, computeAverage());
	}
}

