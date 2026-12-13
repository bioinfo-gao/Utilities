package cs520.hw4.part1;

import javax.swing.JOptionPane;


public class StringTest
{
	public static void main(String[] args)
	{
		try {
			String input=JOptionPane.showInputDialog(
					"Please enter your first name, last name, and age\n (in the exact sequence, seperated with comma, no space before and after input item) ");
			
			input = input.trim(); //delete the possible space in the front and the end 
			System.out.println(input);	
						
			int firstComma = input.indexOf(','); //Extract the first name and the length of first name
			String firstName = input.substring(0, firstComma);
			int lengthOfFirstName = firstName.length();
			System.out.println("First Comma Position at "+ firstComma+ ", First Name : " + firstName +", Length of first name : " +  lengthOfFirstName);
			
			int secondComma = input.indexOf(',', firstComma + 1);//Extract the last name and the length of last name
			String lastName = input.substring(firstComma + 1, secondComma);
			int lengthOfLastName = lastName.length();
			System.out.println("Second Comma Position at "+ secondComma+ ", Last Name : " + lastName +", Length of Last name: " +  lengthOfLastName);
			
			int age; //Extract the age, convert the string to integer type
			String str = input.substring(secondComma + 1);
			age=Integer.parseInt(str);
			System.out.println("Your will be "+ (age+10)+ " in 10 years later.");
		}
		catch (NullPointerException e)
		{
			System.out.println(e);
		}
		catch (StringIndexOutOfBoundsException e)
		{
			System.out.println(e);
		}
		catch (NumberFormatException e)
		{
			System.out.println(e);
		}
	}
}

