package cs520.hw1;
/** 
 * Breaks integer dollar amounts into bills
 * Author: Zhen Gao
 * Edition 1 (07/10/2011)
 */
import javax.swing.JOptionPane;
public class Banking {
	public static void main(String[] args)
	   {   
		//Input
		int amount;
	    String input = JOptionPane.showInputDialog("Please enter the money amount you want to withdraw (only interger number is accepted)");
		amount = Integer.parseInt(input); 
		System.out.println("The amount you entered is "+ amount + " dollars. \n");
        
		//Computation      
	    int hundreds, fifties, twenties, tens, fives, twos, ones;
	    int remainingAmount;
	    
	    hundreds = amount/100;
	    remainingAmount= amount%100;
	    System.out.println("Your hundred dollar bill number is " + hundreds + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    	      
	    fifties = remainingAmount/50;
	    remainingAmount= remainingAmount%50;
	    System.out.println("Your fifty dollar bill number is " + fifties + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    
	    twenties = remainingAmount/20;
	    remainingAmount= remainingAmount%20;
	    System.out.println("Your twenty dollar bill number is " + twenties + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    
	    tens = remainingAmount/10;
	    remainingAmount= remainingAmount%10;
	    System.out.println("Your ten dollar bill number is " + tens + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    	    
	    fives = remainingAmount/5;
	    remainingAmount= remainingAmount%5;
	    System.out.println("Your five dollar bill number is " + fives + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    	    
	    twos = remainingAmount/2;
	    remainingAmount= remainingAmount%2;
	    System.out.println("Your twes dollar bill number is " + twos + ", and the remaining amount is " + remainingAmount + " dollars."); 
	    
	    ones = remainingAmount;
	    System.out.println("Your one dollar bill number is " + ones + "."); 
	    
	    JOptionPane.showMessageDialog(null, "The amount you entered is " + amount +" dollars.\n "
	        + "Hundred dollar bill number is " + hundreds+ ".\n "
	        + "Fifty dollar bill number is " + fifties+ ".\n "
	        + "Twenty dollar bill number is " + twenties+ ".\n "
	        + "Ten dollar bill number is " + tens+ ".\n "
	        + "Five dollar bill number is " + fives+ ".\n "
	        + "Two dollar bill number is " + twos+ ".\n "
	        + "One dollar bill number is " + ones+ ".");  
	    
	   }
	}