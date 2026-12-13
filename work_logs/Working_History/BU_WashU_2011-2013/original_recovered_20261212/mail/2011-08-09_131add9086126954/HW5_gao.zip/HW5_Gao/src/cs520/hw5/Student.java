package cs520.hw5;
public class Student {
	private String name;
	private int[] homeworks ;
	// Constructor
	public Student(String name)
	{
		this.name = name;
		this.homeworks = new int[6];
	}
	// get and set name
	public String getName()	{
	    return name;
	}
	public void setName(String value){ 
	    name = value;   
	}
	
	//set homework grade
	public void setHomeworkGrade(int i, int grade) {
		this.homeworks[i] = grade;
	}
    // return the average homework grade
	public double computeAverage() 
	{	
		int totalpoints=0;
		double average=0;
		for (int i = 0; i < homeworks.length; i++)
		{
			totalpoints = totalpoints + homeworks[i];
			average=((totalpoints)/(double)homeworks.length);	
		}
		return average;
	}
	
	public String toString()
	{
		return String.format("%s's average grade is %.2f", name, computeAverage());
	}
}
