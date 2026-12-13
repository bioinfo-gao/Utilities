package cs520.hw4.part2;

public class Student {
	
	private String 	name;
	private int homework1, homework2, homework3, homework4, homework5, homework6;
	
	public Student(String theName)
	{		this.name = theName;
	}
		
	public void setName(String name) {
		this.name = name;
	}

	public void setHomework1(int homework1) {
		this.homework1 = homework1;
	}

	public void setHomework2(int homework2) {
		this.homework2 = homework2;
	}

	public void setHomework3(int homework3) {
		this.homework3 = homework3;
	}

	public void setHomework4(int homework4) {
		this.homework4 = homework4;
	}

	public void setHomework5(int homework5) {
		this.homework5 = homework5;
	}

	public void setHomework6(int homework6) {
		this.homework6 = homework6;
	}

	public double computeAverage() // return the average homework grade
	{		return (homework1 + homework2 + homework3 + homework4 + homework5 + homework6)/6.0;
	}
	
	public String toString() {
		return String.format("%9s's average grade is %.1f", name, this.computeAverage());
	}
}
