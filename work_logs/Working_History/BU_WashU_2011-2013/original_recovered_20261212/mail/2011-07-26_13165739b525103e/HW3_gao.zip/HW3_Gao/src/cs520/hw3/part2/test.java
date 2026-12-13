package cs520.hw3.part2;

//The Main Class
public class test
{
	public static void main(String[] args)
	{
		Employee 	currentEmployee;

		currentEmployee = new Employee("Alice", 1000);
		System.out.println(currentEmployee.toString());
		for (int hour = 10; hour<=60; hour +=10)
		System.out.println(" "+ currentEmployee.getName() + "'s wage for " + hour + " hours = $ " + currentEmployee.computePayStub(hour));
		
		
		consultant 	c;

		c = new consultant("Bob", 100);
		currentEmployee = c;
		System.out.println(currentEmployee.toString());
		for (int hour = 10; hour<=60; hour +=10)
		System.out.println(" "+ currentEmployee.getName() + "'s wage for " + hour + " hours = $ " + currentEmployee.computePayStub(hour));
		
	}
}
