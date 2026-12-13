package cs520.module1.L3_simpleIO;

// Console Input and Output

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

public class P02_ConsoleTest 
{
	public static void main(String[] args) throws IOException
	{
		String input, output;
		
		int age;

		BufferedReader reader = new BufferedReader(new InputStreamReader(System.in));
		
		System.out.print("Please enter your age: ");
		input 	= reader.readLine();
		age 	= Integer.parseInt(input);
		
		output 	= "You will be " + (age + 10) + " in 10 years!";
		
		System.out.println(output);
	}
}
