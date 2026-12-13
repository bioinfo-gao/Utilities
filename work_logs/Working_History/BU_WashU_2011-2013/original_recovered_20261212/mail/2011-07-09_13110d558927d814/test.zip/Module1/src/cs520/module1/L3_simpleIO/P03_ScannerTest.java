package cs520.module1.L3_simpleIO;

// Console Input and Output, Scanner class


import java.util.Scanner;

public class P03_ScannerTest 
{	
	public static void main(String[] args)
	{
		int age;

		Scanner s = new Scanner(System.in);
		
		System.out.print("Please enter your age: ");
		age = s.nextInt();
		
		System.out.printf("You will be %d in 10 years!\n", age + 10);
	}
}
